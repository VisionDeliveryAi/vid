#!/bin/sh
# Purpose: ViD's GitHub adapter (v0.26.10.9 spec R19, R22–R24) — the one file that calls `gh`, for ticket mode. Every
# call goes through `gh` under the login of whoever runs it: it never asks for, prints, passes or stores a token. The
# first act of every subcommand is `gh auth status`; a failing one stops it (call-cost part 4, C6: inside a call, the sign-in the connect
# checked once, kept in the call's folder, lib.sh vcf; a call that fails then has gh auth status run, and refuses with its words as the
# check would). The calls are an allow-list (ghc below):
# gh auth status, gh repo view, gh label create, gh issue create|edit|view|list|comment|close|reopen (GM-4 K1: reopen, tw-reopen's), gh pr view|list|comment,
# gh repo create (v0.26.10.12.3 R2; FB-2 A1: the one repository mkrepo was given, repo:, spec-repo: or state-repo:, --private), and gh api only for the
# milestone endpoints (repos/<repo>/milestones…) and an issue comment's edit (-X PATCH repos/<the code
# repository>/issues/comments/<id>, tw-post's amendment, fix 3); GM-2 T3, for tw-post's first post in GitHub manual's form: a read
# of an issue's id (repos/<repo>/issues/<n>, a GET), and -X POST of one field to repos/<repo>/issues/<p>/sub_issues (sub_issue_id)
# and to repos/<repo>/issues/<n>/dependencies/blocked_by (issue_id), no other method, endpoint or field. FB-3 A2: gh api graphql, one read-only
# query of one repository, in results-fetch alone (CALL-COST §5.1: and round-read's batched read, a query file of the code repository). ECOSYSTEM (EC-6.3): the hub, a repository of the adapter (the vid-ecosystem
# block's ecosystem:, else .vid/ecosystem's hub:), with its own allow-list (hubok): every call naming it goes there, each inside its
# subcommand's switch — the two listing GETs (repos/<hub>/commits/main, repos/<hub>/pulls?state=open&per_page=100), gh repo view
# <hub> --json url (the fetch's address), the GET of a hub pull request's comments, gh pr comment on the hub; for eco-propose, the
# git data POSTs (repos/<hub>/git/blobs|trees|commits|refs) and gh pr create; for accept, gh pr merge <n> --merge
# --match-head-commit <sha> [--admin]. 0.26.10.28.1 (9.1 C1, stage 9 S2): the first ticket
# mode's subcommands (publish, pull, run-full, session, clone, next-ticket, claim, push, review, merge) are removed,
# with the calls only they made. The code repository is the vid-code block's repo: (ARCHITECTURE.md), else
# .vid/tw/settings' repo:.
# 0.26.10.28.7 (R6): the share, a run's logs sent to a private repository in the user's own account or an organisation they
# own, in every mode (no ticket-mode setting read). Each share subcommand reads the login first; the repository is read
# private and owned before every write, a read that fails a refusal; its commits are authored and committed as ViD
# <vid@export.invalid>, as spec-export's. The calls it adds, each tied to the share repository (SREPO), the login (LOGIN)
# or the one account the user named to invite (WHO): gh api user; gh repo create <SREPO> --private, in share-create
# alone (SCREATE set there alone); gh api users/<WHO> (a read, the name in GitHub's login form, nothing after it); gh api
# orgs/<the repository's owner>/memberships/<LOGIN>; gh api repos/<SREPO>/collaborators/<WHO> (its read, and -X PUT,
# the invitation); gh api repos/<SREPO>/invitations (a read). Whether a run's folder is in the repository already is read
# by git from the fetched main, with no call.
#   share-login  the login, printed; a failing gh auth status says so (exit 1): the bundle stays a file
#   share-create --repo <owner>/<name>   the owner is the login, or an organisation the login is an owner of; made
#                `--private` when missing, or used as it is when private and owned so; then read private and owned
#   share-push --repo <r> --project <p> --run <n> <folder>   runs share.sh scan on the folder (beside this file) and
#                refuses on anything left, with no call after gh auth status; then the repository read private and owned;
#                the folder's files at projects/<p>/<n>/ on main, a fast-forward, never over a run folder already there
#   share-invite --repo <r> --who <login> --shown-write-words --second-yes   refused without either flag, which the skill
#                passes only once it showed the write-access words and the user said yes to invite; the repository read
#                private and owned; on a personal account's repository a person only (an account that reads as an
#                organisation refused); on an organisation's, the person with the Read role; a collaborator, or one
#                invited and pending, not invited again
# The ticket writer's subcommands (v0.26.10.12.3 R2, R7–R9; ViD's repository; repo:, spec-repo:
# and labels-prefix: read from .vid/tw/settings; each act a line of .vid/tw/log):
#   spec-setup   spec-repo: made private when missing (`gh repo create <it> --private`; `spec-repo <name> created`) or
#                checked private (`spec-repo <name> exists`; a public one refused); then spec-export. v0.26.10.26.7 (R12):
#                `spec-setup --make-only` stops before the export, for /vid run's start: the first export is round.sh next's.
#   code-setup   (FB-2 A1) repo:, the code repository, made private and empty when missing (`repo <name> created`), or used as it
#                is (`repo <name> exists`). It, spec-setup and state-setup make through mkrepo, at the connect's repositories' step.
#   spec-export  one commit of exactly PRD.md, DECISIONS.md, BASELINE.md, ARCHITECTURE.md, design/, GRADING-CHECKLIST.md,
#                INVENTORY.md and STAGES.md (FP-P1 F-43: exported whole, in every mode) and TEST-DIFFERENCES.md
#                (INVENTORY.md's difference lines, verbatim), and in GitHub manual TEAM-PLAN.md (FP-P1 F-45: a title and the link to
#                https://github.com/<repo:>/blob/vid-plan/TEAM-PLAN.md) at ViD's HEAD, a path not there
#                named and left out, built in a temporary index and .vid/spec.git (borrowing ViD's objects), authored and
#                committed as ViD <vid@export.invalid>, a fast-forward of the spec repository's main only; `export <c>
#                from=<ViD commit> state=pushed`, or `state=unchanged` when the tree is main's already (nothing pushed).
#                SPEC-ON-GITHUB R5: one with a change to make saves the spec in its home first (home-save, with a home in use), and is
#                refused, nothing exported, when that is: `the spec is not saved on GitHub yet: <why>`.
#                FB-3 B2: with layout: one in GitHub manual (xlocal) the export is kept in the project, at refs/vid/export of ViD's
#                repository (state-save's bundle holds it), `state=local`, its dates the applied commit's, and no spec repository is made,
#                read or pushed; elsewhere the ref follows each export, so a project that changes mode keeps one line of exports.
#                GM-2 T1: in GitHub manual every path at the applied commit (.vid/tw/applied), and no issue form (ViD alone
#                reads it, at HEAD, in every mode), and its commit is main's tree with the export's own files replaced (those it puts there now,
#                and those an earlier export put there, read from main's history), every other file kept; unchanged, and
#                tw-post's freshness check, compare the export's own files alone.
#   tw-sync      `sync main=<the code repository's main, git ls-remote> open=<TW's open tickets>` (each published one's
#                issue state). v0.26.10.28.2 (R3): main=none for an empty repository alone, main=absent for heads with no main; a failed read
#                is refused and records nothing.
#   decide-blocked <issue> <pr>, decide-post <pr> <file>   v0.26.10.24.6: the blocked label, and the decision's comment, for checks/decide.sh
#   spec-stamp   GM-4 K13, read only: with layout: one and spec-stamp:, the first line of the stamp file <spec-path>/<spec-stamp> on
#                the code repository's main (gh api repos/<repo>/contents/<file>?ref=<main's commit>, a GET), the export commit the
#                folder holds; nothing when no stamp is set or found. /vid mode's take-stock reads it (checks/mode.sh)
#   spec-folder   FB-4 B1, read only, in GitHub manual with layout: one (nothing read in another): the names and blob ids of the files in
#                the folder spec-path: on the code repository's main (fold's GETs of git/trees, no file's content), kept in
#                .vid/round/folder for lib.sh's folderis; the repository, its main and spec-path: as the kept read names them, no GET;
#                no main yet, or a read that fails (exit 1, said), leaves the file out
#   rules-read [<path>…]   BL2-3 §4, read only, in GitHub manual alone (refused in another mode): the team's files that state its rules
#                for ViD's posts, at the code repository's main (the round read's, else git ls-remote): one GET of its whole tree (names, ids and
#                sizes), the contributing guides, pull request and issue templates, workflows and, with layout: one, the spec folder's README,
#                letter case ignored, and each path named (a check script a workflow runs; one that is no file of the tree refused), at most 30
#                of at most 256 KB each (the rest named and left out), each by a GET of its contents at main's commit; the labels' names (gh
#                label list) and main's branch rules (a GET, `unread` when GitHub refuses it). All into .vid/tw/rules-src/, replaced whole; a read
#                that fails leaves it as it was. With the record (.vid/tw/post-rules) it says whether its sources changed. Its calls, under
#                RULEREAD (set there and in the round read's comparison alone): the tree GET, the contents GETs, label list and the branch
#                rules' GET. BL2-3 §7: GitHub manual's round read (round-read --bodies) writes .vid/round/rules whole: with a record, the
#                sources changed on main (one tree GET a main and record, .vid/round/rules-at), and the checks failed on ViD's own open publish
#                (gh pr view --json statusCheckRollup); a read that fails leaves it as it was
#   record-read <link>   IR I1: a record the owner names by its GitHub link, read only: <link> is a blob link at a commit,
#                https://github.com/<owner>/<repo>/blob/<40-hex sha>/<path>, or a pull request, https://github.com/<owner>/<repo>/pull/<n>.
#                For each file (the blob's; or each Markdown file the pull request changes and does not delete, read at its head commit,
#                in path order) one line `record: <the blob link at that commit>`, then the file's text. Its calls are GETs alone, of
#                repos/<owner>/<repo>/pulls/<n>, its files and contents/<path>?ref=<sha>; it writes nothing anywhere (no record, no cache,
#                no GitHub write; the start-up recovery of a stranded .vid/.old.<pid>.<name> folder is skipped), each name read as itself,
#                never as a pattern. Refused: a run anywhere but the top of ViD's repository, a link of neither form, a blob link at a
#                branch or tag or whose path holds ? or # (a line permalink), a pull request with no Markdown file, and in GitHub
#                manual, where a record reaches ViD only as the owner's copy committed in ViD's repository.
#   pr-body <pr>   0.26.10.29.5 (DP-1 R2, R8): the pull request's description, printed whole, read only (gh pr view), for checks/decide.sh's
#                Decisions section and checks/decisions.sh record
#   ask-reads <folder> [body <pr>]… [blocked <issue> <pr>]   call-cost part 8 (§8.2): decide.sh decide's reads in one process, one sign-in:
#                pr-body's and decide-blocked's, each into the folder (body-<pr>, blocked), a failed one's words in fail-body-<pr> or fail-blocked
#   results-fetch   v0.26.10.24.5: .vid/code, the copy checks/results.sh reads: 0.26.10.28.4 (M5), the vid-results/* reports and every other head's commits, no file of the code;
#                FB-3 A2: of a report branch its own folder alone, the rest never named or sent; one with no such folder left out, in .vid/round/reports-skipped
#                CALL-COST §8.2 (part 8): the new reports' work in one git batch (their folders' trees, their commits, every ref moved or dropped), the
#                proof of each report's ref in one; `git gc --prune=now` only when an object no report holds is found (then the proof again, as
#                before) or when 1,000 loose objects or more stand (git count-objects)
#   probe        CALL-COST §5.4 (part 8), the wait's change probe, read only, with no sign-in check unless a call fails (NOAUTH): `item <n>
#                <updated>` (the code repository's newest updated issue or pull request, one GET, per_page=1, as watch.sh's views key), `main <commit,
#                none or absent>` and `result <id> <commit>` a report branch (one git ls-remote --heads of the address .vid/round/code-url keeps),
#                tab-separated, as round-read --watch keeps them for the step's read in .vid/round/probe (the GET before the read, main and the
#                reports as its ptail read them); with a hub, `hub <its main>` too (hub-list --main's GET), none when that GET fails; with a home of the
#                spec in use, `home <n> <updated>`, its newest updated pull request by the same GET there, none when it fails. Any other call
#                that fails refuses, exit 1, and the wait reads whole
#   lock-renew --wait   the wait's renewal (round.sh wait): no sign-in check unless a call fails (NOAUTH), and the state repository's
#                address as the lock's last take or renewal kept it in .vid/round/state-url (`<repo> <address>`; round.sh drops it when a
#                renewal fails), so a renewal is one push
#   lock-free --closed "<words>"   the owner's word that the conversation holding the lock is closed: its lock freed, `lock-closed session=<s>
#                words="…" at=…` in .vid/tw/log, only when this folder on this computer pushed that lock last and its processes, where they
#                are known (.vid/round/lock-proc), have ended. lock-take needs no word where they are seen to have ended
#   pr-files <p> [<path>]   FB-3 A1.4: GitHub's list of a pull request's files (a GET of repos/<repo>/pulls/<p>/files), printed and kept nowhere, no file
#                of it written: a line a file, its path, status, lines added and deleted, earlier path and patch|none (none: GitHub gives no
#                change), tab-separated; with a path, that file's line less its path, then its change. checks/review.sh show's one read
#   closing-prs <issue>…   FB-3 A1.4: the merged pull requests GitHub keeps as closing each issue, `<issue> <p> <merge>` tab-separated, read
#                only: a graphql query of 50 issues; a number that is no issue is left out
#   own-refs     FB-3 A1.4: ViD's own reviews, .vid/decide/review/<id>/, as the refs vid-results/<id> of .vid/code (results-fetch makes them too)
#                0.26.10.28.1 (S5): a working clone found there is moved aside to .vid/code.old-<UTC>, saying so, and the bare copy cloned
#   tw-post [--amend <n>] [--words "<w>"] [--title "<t>"] <ticket>   (--words and --title in GitHub manual alone) refused when writer.sh check refuses it, writer.sh fresh finds it stale (the plan,
#                the export or its ticket work moved since it was written) or its export is not the spec repository's
#                main at ViD's HEAD; else an issue labelled <prefix>ticket (a placeholder, then the body and comments of
#                writer.sh parts), or issue n's body replaced, a comment naming the amendment, and each earlier writing's
#                part comment edited to say it is replaced, naming the current writing (a line `writing <id>`) and its part comments (fix 3);
#                `published|amended <n> <the meta's fields> parts= at=`, then `sent <row> ticket=<n> hash=<h>` per row.
#                GM-4 F6: the issue form below is the setup's (issue-form: set), in either mode; without it part 1 is the body.
#                GM-2 T3: in GitHub manual a first post takes the owner's words (--words, refused without them) and may take a title
#                in them (--title); it is made in the project's own issue form (issue-form:, at HEAD; refused without it, or for a
#                placeholder it does not know, or a form lacking one every ticket needs), every part a comment, a sub-issue of
#                issue-parent: when set, blocked by the tickets of the steps it builds on (never one that fakes it, or that builds on
#                one that does, SP-F87), and each published ticket whose step builds on its own blocked by it so; its line ends `form=<the form's hash> words="<the words>"`, with .vid/tw/form/issue-<n>
#                and .vid/tw/body/issue-<n> (§5). The calls it adds: gh api repos/<repo>/issues/<n> (a read of its id), and, in that
#                post alone, -X POST …/issues/<p>/sub_issues -F sub_issue_id=<id> and …/issues/<n>/dependencies/blocked_by -F issue_id=<id>.
#                GM-2 T5, T6: in GitHub manual an amendment (--amend <n>, never --title) also takes the owner's words, refused
#                without them; its title is never changed, and its body only where ViD's own text stands as ViD wrote it: a ticket
#                posted in the form has each placeholder's kept filling (.vid/tw/form/issue-<n>) that the body still holds refilled,
#                any other left and named; one whose body is ViD's part 1 (not taken over from comments) has its first line alone
#                say it is replaced, unless the team changed that line; one taken over from comments keeps its body. Every part is
#                a comment, the earlier ones marked replaced; the notice names the cause (the writer's why line, the move's own),
#                each test added (the team's own additions marked), restated or taken out, each body line left, and the top-up's
#                size flag (writer.sh topup); its line ends `[form=<hash>] added=<ids> [size=<added>/<tests>] words="<the words>"`;
#                the kept body ids added to (.vid/tw/body/issue-<n>), and a `moved` line in .vid/next/team-answers for each test it
#                takes out. Two calls of the post: gh issue view <n> --json body (a read) and gh issue edit <n> --body-file.
#   tw-close <n> a withdrawal writer.sh due owes, the issue commented and closed as not planned: by a plan change, its comment
#                naming the newest change (`withdrawn <n> decision=<id>`), or, 0.26.10.28.6 (R2), a fix ticket whose rows were all ruled
#                known limits, its comment saying so (`withdrawn <n> decision=known-limit rows=<rows>`).
#                GM-2 T6: in GitHub manual `tw-close --words "<w>" [--cause "<line>"] <n>`: refused without the owner's words; its
#                comment names the cause (the owner's word by default) and where each test went, never a plan change; its line ends words=.
#   tw-team-no <n> <id> <added|dropped>   (GM-2 T7) GitHub manual's no to a team change: one comment on ticket n, saying the test
#                stays as the ticket had it; `team-no <n> <id> <kind> at=` logged. checks/team-change.sh calls it and records the answer.
#   tw-outside <n>  a published ticket closed outside ViD, read once: withdrawn (`withdrawn <n> decision=closed-outside`), or nothing changed.
#   0.26.10.29.2: tw-close's comment names the change's why and where each row went, on the issue and each open pull request (R3, R11),
#                and logs `handover`; tw-post --amend's names the cause and each row added, removed or changed, there too (R11);
#   tw-tell <n>  (R11) a known-limit fix ticket a pull request names, told so on the issue and the pull request (`told <n> limits=`);
#   tw-handovers [<n>…] (R3) the handovers of what writer.sh due owes, logged before any ticket is written (the round and tw-hand call it);
#                BL-B1 R6: with tickets named, of those and the open tickets holding the rows they gain alone (writer.sh handovers <n>…)
#   tw-hand …    (R12) the ticket writer called by hand: the lock, the saved records, the post and the save, in the run's order.
#                BL-B1 R6 (F-54): amend <n> [<n>…], one preparation (the export, the sync, the read, the handovers of those tickets alone),
#                then each ticket amended in turn, a --words or --cause going to each ticket named before it that has none yet; one
#                refused refuses alone (`ViD github: #<n> not amended: <why>`, exit 1, what was posted saved). BL-B1 R7: its first line
#                `expected: …` (lib.sh took), an amendment's for all its tickets, a publish's, a fix's or a reached ticket's for one; each
#                post's seconds kept in .vid/tw/took (amend: its own and its share of the preparation; publish: the whole call)
#                GM-4 K1 (J1): the one path of every ticket that goes out: publish (tw-publish), amend, withdraw, reopen (tw-reopen), fix
#                and reached, each with the owner's words (--words, required in GitHub manual, kept on the log line); exit 3 held.
#                record <n> <step> --words "<w>" (GitHub manual alone): a ticket the owner posted by hand recorded (tw-record), nothing posted.
#   tw-publish <step>  (GM-4 K1) the admission (plan.sh start), the publish's warnings, the write, its check and the post, with no lock or
#                save of its own: tw-hand publish and round.sh next wrap it. tw-reopen <n> (E6) a closed ticket reopened, one comment.
#   tw-record <n> <step> --words "<w>"  tw-hand record's act: the writing ViD would post for the step now (the step's ticket, or a
#                follow-up when it has one), #<n>'s body read once and its test ids kept (.vid/tw/body/issue-<n>), and a `published <n> …
#                taken-over=comments writing=… at=… words=…` line, as the take-stock logs a ticket taken over; nothing posted. No lock or save of
#                its own. Exit 1 refused; 3 held (the admission's lines printed); 4 the write refused, nothing written.
#   tw-act amend|withdraw|tell|note <n> | new <write's arguments>  (GM-4 K1; FP-P3 R3: note) one act's steps (the write, a fix or reached ticket's
#                warnings, the post), no lock or save of its own: tw-hand's acts and round.sh's owed lines run it; exit 4 the write refused.
#                tw-post, tw-close and tw-tell, outside the round (VID_CALLER=round, GM-4 F2: the one caller mark), refuse while another
#                live session holds the lock and while .vid/state-at is not the saved head.
# BL2-3 §5, §6: the team's own rules for ViD's posts, in GitHub manual with a record (.vid/tw/post-rules holding a rule or a form line;
# checks/post-rules.sh reads it): at every issue create and pr create its caller names as a post (PKIND: ticket in tw-post, spec-ticket
# and pr in spec-publish, ask in deploy-ask, grade-ask and run-ask), ghc checks the title and body against the title and section rules
# of the post and its family, a breach refusing the call with nothing made, and adds one --label a label rule; no edit is checked. The
# spec publish checks its three drafts (the pull request's, the ticket's and the commit's) before its first git data call, takes the
# forms pr, spec-ticket and commit, and the call that makes its ticket appends each pr trailer rule's line to the pull request's body
# (one pr edit) and puts each commit trailer rule's line on the publish's second commit, the one naming its ticket (with none, `Issue: #<n>`); a ticket
# an earlier call left owed is made with them too, the head's tree and parent read from .vid/code. The asks take the form ask. After
# each issue made, the parent rule's sub-issue link (the call tw-post makes, under PARENTPOST) and each parent-list rule's line
# `- [ ] #<n>` added to that section of the parent's body (gh issue view, gh issue edit --body-file), `listed|unlisted <n> parent=<p>`
# in .vid/tw/log; a refusal said in one line, the issue kept, nothing retried. With no record, every call as before.
# GitHub manual (GM-1, phase 1): state-setup, ViD's own private state repository (state-repo:) made or checked (FB-2 A1: through mkrepo,
# at the connect, in both GitHub modes); the lock, state-save and state-restore use state-repo:, else, for a project approved before RECORDS-REPO R1
# (a new one names it in its setup, in both modes), the spec repository, one rule in every mode (GM-4 F2, stloc;
# FP-P2 REC-1: state-save refuses, saving nothing, when the saved head is not this folder's .vid/state-at (the head it last restored or
# saved; a first save, with no saved head, passes) or when the lock names another session; FP-P2 REC-2: a restore into a project keeps
# the records it replaces in .vid/replaced/<time> (the newest five kept) and says so, writes state-at, the commit it fetched, as soon as
# the records are in, and refuses while .vid/landing/ marks a landing stopped before it ended (FP-P2 OW-5); FP-P2 OW-5: state-save
# refuses while .vid/landing/ exists too, and tw-hand rolls a stopped landing back first (lib.sh landing_recover);
# LIVE-PANELS §4: in GitHub auto state-save then posts ViD's console on vid-state/console there, in a push of its own (cpost);
# the switch to GitHub manual asks state-repo:), and the saved records hold .vid/next/ too, and in GitHub manual of .vid/round/ the one read and the read before it alone (GM-4 F3, I2; GM-2 T12). ticket-writing <n> <file> and round-read read only; round-read --bodies's one new call (GM-4 F3), a GET of
# repos/<repo>/issues/<n>/sub_issues, is on the allow-list with no method but GET and no field.
# GM-4 K13: spec-publish [<export commit>], with layout: one, the export mirrored into spec-path: on the code repository: its calls,
# inside spec-publish alone (SPUB set there alone), are (FB-3 B1) GETs of git/trees/<tree>, names and ids alone, and -X POST --input <file> of repos/<repo>/git/blobs, git/trees, git/commits and
# git/refs (no field), -X PATCH --input <file> of git/refs/heads/vid-spec/<hex> (its own branch moved, no field), gh pr list's read
# of that branch's open pull request and gh pr create, and (FB-1 B1) gh pr close of an older folder pull request it replaces; nothing pushed from this machine (the one request to GitHub beside "never push to the code
# repository"), and nothing of the code read or sent: main's commit and tree are read from .vid/code. FB-3 B1: it changes only files
# ViD put in the folder; in GitHub manual with `spec-publish: hand` it writes nothing to GitHub, and spec-publish #<pr> reads the team's own publish.
# SPEC-ON-GITHUB R9: and gh pr view of the newest folder pull requests, their state alone, when a file it replaces is not the export's
# FP-P1 F-45 (§14 design 3 to 5): team-plan, GitHub manual alone (recorded: never in a /vid mode call that has not recorded it), run by connect.sh end before state-save: the list made again
# (next-page.sh write; a write that fails leaves the copy as it was); with no .vid/face/team-plan.md, no request and nothing printed;
# a copy equal to the body last written to the same repo: (.vid/tw/team-plan-body, its first line `repo: <owner/name>`, the drawn-at
# line left out of the comparison), no request; else, on the code repository, under TPLAN set there alone: a GET of
# git/ref/heads/vid-plan, a POST of git/trees holding TEAM-PLAN.md alone, inline (no base_tree), a POST of git/commits parented on the
# head read (none when no branch), then a PATCH of git/refs/heads/vid-plan, never forced (`team-plan written <12 hex>`), or a POST of
# git/refs making refs/heads/vid-plan (`team-plan made <12 hex> <the file's link>`); the body kept. GitHub refusing any of them: one
# line, `team-plan unwritten — <GitHub's words>`, exit 1, the body not kept. No git push, nothing merged, no pull request.
# GM-3 S1: tickets [<folder>], read only, the published tickets on the allowed issue list and view calls (its lines at the subcommand); spec-fetch,
# read only, the spec repository's main fetched into ViD's copy, .vid/spec.git (specgit), nothing pushed (FB-3 B2: xlocal, from refs/vid/export, no network).
# FB-3 E1: ticket-decided <n>, read only, a ticket's state and its newest accepting decision comment, one allowed issue view.
# ECOSYSTEM (EC-3, EC-6.3, EC-7, EC-8), the hub's subcommands, in every mode (develop's impact #<n> and accept included), each on
# the hub alone, refused when no hub is named:
#   hub-list [--main]   `main TAB <40 hex>`, then `pr TAB <n> TAB <head 40 hex> TAB <base 40 hex>` a line per open pull request,
#                in number order, every page read; with --main the first line alone, one GET. Printed only when both reads are whole
#   hub-fetch [<n> …]   the hub's main into .vid/hub.git's refs/hub/main and each named pull request's head (refs/pull/<n>/head, as
#                GitHub keeps it) into refs/hub/pr/<n>; .vid/hub.git made bare when missing; one fetch, no other ref touched
#   hub-comments <n>   every page of a hub pull request's comments, `comment TAB <author> TAB <its lines joined by " / ">` a line
#   hub-comment <n> --body-file <f>   one comment on a hub pull request
#   hub-merge <n> <head 40 hex> --words "<the owner's words>" [--admin]   EC-8.4, accept's alone (checks/ecosystem.sh accept passes
#                the owner's words): refused without non-empty words, naming accept's door; else gh pr merge <n> --repo <hub> --merge
#                --match-head-commit <head> [--admin], under ECOACC; GitHub refuses it when the pull request's head is no longer <head>
#   eco-propose [--breaks "<why>"] <candidate folder> "<words>"   EC-6.1, in the GitHub modes (develop: refused, the hand form is
#                ecosystem.sh lay): the hub's main fetched; ecosystem.sh check and impact run on the candidate; a hard break impact
#                flags, or a judged break (--breaks, this system's own judgement of it), opens nothing unless the owner's words name
#                it (a version by `<id> v<n>`, a line that does not parse by its path, a judged break by the system); then, under
#                ECOPUB, the files and the page pages/vid-eco-<system>-<n>.html (ecosystem.sh lay) as git blobs, one tree on main's (as
#                .vid/hub.git makes it here), one commit, the branch vid-eco/<system>-<n> (<n> past every such branch on the hub and
#                every such page on its main), the pull request into main, and impact's result its first comment. Nothing pushed from
#                this machine, nothing merged
# The planner's setup (v0.26.10.12.3.1 R3), read only — gh auth status and gh repo view alone:
#   access       one line each: `access gh — signed in` (or not, then it stops); for repo: and, in both layouts (GM-4 J5; FB-3 B2: but
#                with layout: one in GitHub manual), spec-repo: of .vid/tw/settings — not set yet, reached (its permission, private or
#                public; a public spec repository is not ready) or not reached (gh's words); a reached code repository that holds
#                commits or has open issues or pull requests (one gh repo view --json isEmpty,issues,pullRequests, the counts their
#                totalCount) ends its line `; holds commits, <i> open issues, <p> open pull requests` (`holds no commits` when empty);
#                then `access: ok`, or `access: <n> of <m> not ready`. Exit 0; 2 on a usage error. It never creates, edits or pushes.
# The planner's subcommands (ViD's repository; they write only labels, comments and milestones):
#   comment <issue> --body-file <f>   (`ticket … state=commented` for a ticket) · label <issue> [--add <l>]…
#                [--remove <l>]… (the prefix added) · close <issue> | close --milestone <stage> --commit <sha>
#                (the milestone's description names the commit; `milestone … state=closed commit=`).
# Usage, one line a group (the usage message says the same):
#   sh checks/github.sh access
#   sh checks/github.sh spec-setup [--make-only] | spec-export | spec-publish [#<pr>] [--words "<w>"] [<export commit>]
#   sh checks/github.sh code-setup | state-setup | ticket-writing <n> <file> | tickets [<folder>] | ticket-decided <n> | spec-fetch
#   sh checks/github.sh tw-sync | tw-post [--amend <n>] [--words "<the owner's words>"] [--title "<a title>"] <ticket> | tw-outside <n>… | tw-close [--words "<w>"] [--cause "<line>"] <n> | tw-team-no <n> <id> <added|dropped> | tw-tell <n> | tw-handovers [<n>…] | tw-reopen [--words "<w>"] <n> | tw-publish <step> [--words "<w>"] [--title "<t>"] | tw-act <amend|withdraw|tell|note> <n> | tw-act new <write's arguments> [--words "<w>"] [--cause "<line>"] | tw-task --task "<line>" --serves "<#n|stage N|none>" --why <file> --done <file> [--to <token|->] [--tooling] [--adopts <p>] [--words "<w>"] | tw-task <key> | tw-record <n> <step> --words "<w>"
#   sh checks/github.sh tw-hand write <writer.sh write's arguments>|close <n>|tell <n>|publish <step> [--words "<w>"] [--title "<t>"]|amend <n>|--withdraw <n> [<n>|--withdraw <n>…] [--words "<w>"] [--cause "<line>"]|withdraw <n> [--words "<w>"] [--cause "<line>"]|withdraw t<k> --words "<w>"|reopen <n> [--words "<w>"]|fix <key> [--words "<w>"]|reached [--words "<w>"]|task <key> [--to <token|->] [--title "<t>"] [--words "<w>"]|record <n> <step> --words "<w>"
#   sh checks/github.sh decide-blocked <issue> <pr> | decide-post <pr> <file> | pr-body <pr> | ask-reads <folder> [body <pr>]… [blocked <issue> <pr>] | results-fetch | own-refs | pr-files <pr> [<path>] | closing-prs <issue>… | look-read <UTC time> | round-read [--bodies]
#   sh checks/github.sh record-read <a blob link at a commit, or a pull request link>
#   sh checks/github.sh rules-read [<path>…]
#   sh checks/github.sh deploy-ask|grade-ask --stage <N> --commit <c> --title <t> --body-file <f> | run-ask --step <s> --commit <c> --title <t> --body-file <f> | ask-text <n> [--body-file <f>]
#   sh checks/github.sh state-move <owner/name> --words "<w>" | state-move [--start] | records-place | records-old | copy asked|no|push|held | copy set <owner/name> --words "<w>"
#   sh checks/github.sh in-charge [--take "<words>" | --first | --settle] | hand-over <login> [--words "<w>"]
#   sh checks/github.sh home-setup | home-save | home-place | home-open <owner/name> --words "<w>" [--take-over "<w>"]
#   sh checks/github.sh change-open <owner/name> | change-who | change-list [<n>|i<n>…] | change-fetch <n> <head> <bare repository> | change-put <branch> <commit> <body file> [<n>] | change-say <n> <file> [--close] | ask-put <body file> [<n>] | ask-say <n> <file> | ask-say <n> --close
#   sh checks/github.sh state-save | state-restore [<repo>] | lock-take [<session>] | lock-renew [--wait] | lock-free [--closed "<the owner's words>"] | team-plan
#   sh checks/github.sh probe
#   sh checks/github.sh comment <issue> --body-file <f> | label <issue> [--add <l>]… [--remove <l>]… | close <issue> | close --milestone <stage> --commit <sha>
#   sh checks/github.sh registry-sync | holder-label <token> | contract-sync
#   sh checks/github.sh tell-post <issue> <file> | board-open <token|-> | board-close <token>
#   sh checks/github.sh hub-list [--main] | hub-fetch [<n> …] | hub-comments <n> | hub-comment <n> --body-file <f> | hub-merge <n> <head> --words "<words>" [--admin] | eco-propose [--breaks "<why>"] <candidate folder> "<words>"
#   sh checks/github.sh review-open <k> <owner/name> | review-read <k> | review-say <k> <key> <id> <file|-> [--close] | review-end <k>
#   sh checks/github.sh share-login | share-create --repo <owner/name> | share-push --repo <owner/name> --project <p> --run <n> <folder> | share-invite --repo <owner/name> --who <login> --shown-write-words --second-yes
# serves: both (0.26.10.28.7, R6: the share works in every mode; tickets before it)
set -u
IFS='
'
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
usage() { sed -n '/^# Usage, one line a group/,/^set -u/p' "$0" | sed '1d;$d;s/^#   /    /' | { echo 'ViD github: usage —'; cat; } >&2; exit 2; }
# FB-2 B1: in spec-publish (SPX) a refusal right after a failed GitHub or git network call ($W/gfail, kept by keeperr) is that call
# unfinished: spfail, exit 5, the reply on the line; any other refusal is a rule's, exit 1
gref() { [ -z "${W:-}" ] || { [ ! -f "$W/netfail" ] || signnow; [ ! -f "$W/signout" ] || signref; }; [ "${SPX:-}" != yes ] || [ ! -f "$W/gfail" ] || { _g=$(ghwhy "$W/gfail"); spfail "$*${_g:+ (GitHub: $_g)}"; }; [ -z "${HKL:-}" ] || echo "$HKL" >&2; echo "ViD github: refused — $*" >&2; exit 1; }
# call-cost part 4, C6: a refusal of a process that took the call's kept sign-in (AUTHK), after one of its GitHub calls failed
# ($W/netfail: a gh call, a git ls-remote or fetch, the save's push), checks the sign-in first, once (signnow), so a sign-in lost
# mid-call is refused as such whichever call failed, gh's or git's; a refusal with no call failed checks nothing.
# signref: a sign-in lost mid-call (signnow kept gh's logged-out words in $W/signout) refuses as auth() does, gh's words first, in place
# of the refusal its call would have made; written to the process's own standard error (fd 9, kept at its start), so a call whose
# errors a caller sends elsewhere never swallows them; the words said once (signout.said after), each later refusal its line alone
# authref: gh auth status failed otherwise mid-call (signnow kept its words in $W/authfail): a later gh call of the process refused as
# auth() refuses such a failure, gh's words first, once (GitHub out of reach: the call goes no further, as when auth() checked it)
authref() { if [ ! -f "$W/authfail.said" ]; then sed 's/^/    /' "$W/authfail" >&9; : > "$W/authfail.said"; fi
  gref 'gh auth status failed (its words above); it may not be the login: check the network and the machine'"'"'s load, then run gh auth status by hand' 2>&9; }
signref() { if [ ! -f "$W/signout.said" ]; then sed 's/^/    /' "$W/signout" >&9; : > "$W/signout.said"; fi
  echo 'ViD github: refused — gh auth status fails — log in with gh auth login (ViD never handles a token)' >&9; exit 1; }
# ghwhy <file>: GM-4 proof D2, D6: GitHub's reply a failed call saved, its lines joined into one (a push's `To <address>` and
# hints left out), so a refusal can say what GitHub answered
ghwhy() { grep -v -e '^To ' -e '^hint:' -e '^[[:space:]]*$' "$1" 2>/dev/null | sed 's/^remote: *//' | head -n 4 | paste -sd '|' - | sed 's/|/; /g'; }
# keeperr <command…> (FB-2 B1): in spec-publish alone, a GitHub or git network call whose stderr is kept and passed on as before: left
# in $W/gfail when the call fails, removed when it succeeds; elsewhere the call as it is
keeperr() { [ "${SPX:-}" = yes ] || { "$@"; return; }; rm -f "$W/gfail"; _ke=0; "$@" 2> "$W/gerr" || _ke=$?; cat "$W/gerr" >&2; if [ "$_ke" = 0 ]; then rm -f "$W/gerr"; else mv "$W/gerr" "$W/gfail"; fi; return "$_ke"; }
# putd <folder> <copy>: a folder replaced in four steps — the copy beside it as .put.$$.<name>, the live one aside as .old.$$.<name>,
# the copy in, the old one removed; a step that fails stops it with the live folder whole (v0.26.10.28.1, R6); each rename through mvr (0.26.11.1.4, R6)
putd() { _q=$(dirname "$1")/.put.$$.$(basename "$1"); _o=$(dirname "$1")/.old.$$.$(basename "$1"); rm -rf "$_q" && cp -R "$2" "$_q" || { rm -rf "$_q"; return 1; }
  if [ -e "$1" ]; then mvr "$1" "$_o" || { rm -rf "$_q"; return 1; }; fi; mvr "$_q" "$1" || { [ ! -e "$_o" ] || mvr "$_o" "$1"; rm -rf "$_q"; return 1; }; rm -rf "$_o"; }
# a state-restore stopped between its two renames left .vid/.old.<pid>.<name> and no live folder: it is renamed back first
# (IR I1, FB-3 A1.4: never by record-read nor pr-files, which change nothing under the project)
[ "${1:-}" = record-read ] || [ "${1:-}" = pr-files ] || for _o in .vid/.old.*.decide .vid/.old.*.tw .vid/.old.*.plans .vid/.old.*.plan .vid/.old.*.next .vid/.old.*.tell .vid/.old.*.results; do [ -d "$_o" ] && [ ! -e ".vid/${_o##*.}" ] || continue; mvr "$_o" ".vid/${_o##*.}"; done
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; exec 9>&2   # fd 9: this process's own standard error (signref)
# call-cost part 4 (§4.4, §5.6): VCF, the call's folder this process uses (lib.sh vcf), none outside a call; AUTHK, the sign-in read
# from it (auth). gct <what>: one line of the call's count of GitHub calls: each gh call (ghc), git ls-remote and fetch (gn) and push
VCF=$(vcf) || VCF=''; AUTHK=''; AUTHF=''
gct() { [ -z "$VCF" ] || printf '%s\n' "$1" >> "$VCF/count" 2>/dev/null || :; }
# call-cost part 8 (§4.3, §8.1): gpost <ghc's arguments>, in a call, the issue of the code repository a write names, a number a line in the
# call's folder's posted (gpn), so GitHub manual's own work reads it again after (round.sh's scoped read): an issue's comment, close,
# reopen or edit, and a gh api write on one of its paths (repos/<code>/issues/<n>/…); an issue made, by its log line (twlog). A pull
# request's post (comment, create, close, edit) names no issue: `-`, so the scoped read is made and reads the pull-request lists afresh
gpn() { case ${1:-} in ''|*[!0-9]*) return 0 ;; esac; printf '%s\n' "$1" >> "$VCF/posted" 2>/dev/null || :; }
gpost() { case "$1 ${2:-}" in
    'issue comment'|'issue close'|'issue reopen'|'issue edit') _gr=''; _gk=''; for _ga in "$@"; do [ -z "$_gk" ] || { _gr=$_ga; _gk=''; }; [ "$_ga" != -R ] || _gk=1; done
      [ "$_gr" != "$REPO" ] || gpn "${3:-}" ;;
    'pr comment'|'pr create'|'pr close'|'pr edit') _gr=''; _gk=''; for _ga in "$@"; do [ -z "$_gk" ] || { _gr=$_ga; _gk=''; }; [ "$_ga" != -R ] || _gk=1; done
      [ "$_gr" != "$REPO" ] || printf '%s\n' - >> "$VCF/posted" 2>/dev/null || : ;;
    'api '*) _gw=''; _gi=''; for _ga in "$@"; do case $_ga in -X|-f|-F|--input) _gw=1 ;; "repos/$REPO/issues/"[0-9]*) _gi=${_ga#"repos/$REPO/issues/"}; _gi=${_gi%%[!0-9]*} ;; esac; done
      [ -z "$_gw" ] || [ -z "$_gi" ] || gpn "$_gi" ;; esac; }
# FIX-BATCH-T2 (OW-1): a git call to GitHub that moves nothing ends. Over https, under 1 byte a second for 60 seconds (git's http
# transport, exit 128); over ssh, a handshake or a connection silent for a minute. Each only when the user set none: the variables
# would override git's own setting, so git's setting for GitHub (a GitHub-specific one counts) and the environment's win
if [ -z "${GIT_HTTP_LOW_SPEED_LIMIT:-}" ] && [ -z "$(git config --get-urlmatch http.lowSpeedLimit https://github.com 2>/dev/null || true)" ]; then GIT_HTTP_LOW_SPEED_LIMIT=1; export GIT_HTTP_LOW_SPEED_LIMIT; fi
if [ -z "${GIT_HTTP_LOW_SPEED_TIME:-}" ] && [ -z "$(git config --get-urlmatch http.lowSpeedTime https://github.com 2>/dev/null || true)" ]; then GIT_HTTP_LOW_SPEED_TIME=60; export GIT_HTTP_LOW_SPEED_TIME; fi
if [ -z "${GIT_SSH_COMMAND:-}${GIT_SSH:-}" ] && [ -z "$(git config --get core.sshCommand 2>/dev/null || true)" ]; then GIT_SSH_COMMAND='ssh -o ConnectTimeout=60 -o ServerAliveInterval=15 -o ServerAliveCountMax=4'; export GIT_SSH_COMMAND; fi
# 0.26.12.12.0 (PH-1): every gh call, and git's ls-remote, fetch, push and clone, with a time limit (checks/net.sh): past it the call and what
# it started are stopped, exit 124, one line on standard error, `ViD github: git fetch gave no answer in 60 s: given up`, and the caller
# refuses as for any failed call. Loaded in ticket mode, and for state-restore, which runs before there is a RUN-STATE; never for share-*
# nor in local develop, whose calls stay as they are. NETON, loaded. git's limits are net.sh's: ls-remote 120 s, fetch and push 600 s, each
# with one more try. gh's are here: 300 s (a paged read of a large repository is one call), gh auth status and gh repo view 60 s, and never
# a second try, as a comment or an issue may have landed. The lock's calls: 60 s each, one try, so a renewal ends before the lock is cold.
# VID_NET_LOCK, VID_NET_GH, VID_NET_SIGN: the self-test's shorter limits
# tkmode: RUN-STATE says mode: tickets; read by the shell itself, as every start of this script asks and no program is started for it
tkmode() { [ -f .vid/RUN-STATE.md ] || return 1; ( set -f; _s=$(printf ' \t\r'); while IFS= read -r _l || [ -n "$_l" ]; do case $_l in mode:*tickets*) IFS=$_s; set -- ${_l#mode:}; [ "$#:${1:-}" != 1:tickets ] || exit 0 ;; esac; done; exit 1 ) < .vid/RUN-STATE.md; }
NETON=''; case ${1:-} in share-*) ;; state-restore) NETON=1 ;; *) ! tkmode || NETON=1 ;; esac
if [ -n "$NETON" ]; then NETN='ViD github'; . "$HERE/net.sh"; NET_D=$W
  case ${1:-} in lock-take|lock-renew|lock-free) NET_L=${VID_NET_LOCK:-60}; NET_R1=1 ;; esac
  gh() { ( case "${1:-} ${2:-}" in 'auth status'|'repo view') _gl=${VID_NET_SIGN:-60} ;; *) _gl=${VID_NET_GH:-300} ;; esac; NET_L=${NET_L:-$_gl}; NET_R1=1
    case ${1:-} in api) _gl='gh api' ;; *) _gl="gh ${1:-} ${2:-}" ;; esac; net_call "$_gl" short command gh "$@" ); }
fi
# gn <command…> (OW-1): a read of GitHub (ls-remote, fetch), run once more after VID_NET_WAIT seconds (5) when git itself failed (exit
# 128); any other exit is the command's answer, kept. Each try's output in its own file, so a cut-off first answer is never printed twice
# nofirst <a copy of the records>: `first: -` in the head of each Slack draft in it, whose earlier form held the first line of the message it answers:
# somebody else's words, which never go to GitHub. The draft on this machine is not touched, so one approved there can still be sent there
nofirst() { for _nf in "$1"/next/slack-send/S-*; do case ${_nf##*/S-} in ''|*[!0-9]*) continue ;; esac; awk '$0 == "text:" { t = 1 } !t && index($0, "first: ") == 1 { $0 = "first: -" } { print }' "$_nf" > "$W/nfd" || return 1; cmp -s "$W/nfd" "$_nf" || put "$_nf" < "$W/nfd" || return 1; done; }
gn() { _gf=$(mktemp "$W/gn.XXXXXX") || return 1; _gr=0; gnct "$@"; "$@" > "$_gf" || _gr=$?; if [ "$_gr" = 128 ]; then sleep "${VID_NET_WAIT:-5}"; _gr=0; gnct "$@"; "$@" > "$_gf" || _gr=$?; fi; cat "$_gf"; rm -f "$_gf"; [ "$_gr" = 0 ] || : > "$W/netfail"; return "$_gr"; }
# gnct <gn's command…> (call-cost part 4): its line of the call's count, `git <ls-remote|fetch|clone>`, none for a fetch from a bundle or the spec mirror (no network)
gnct() { [ -n "$VCF" ] || return 0; for _gnc in "$@"; do case $_gnc in *.bundle|.vid/spec.git) return 0 ;; esac; done; for _gnc in "$@"; do case $_gnc in ls-remote|fetch|clone) gct "git $_gnc"; return 0 ;; esac; done; gct git; }
REPO=''; SHARE=''; SCREATE=''; MKREPO=''; FORMPOST=''; RECREAD=''; RR=''; SPUB=''; TPLAN=''; COLREAD=''; OTHR=''; HKL=''; HKN=''; HM=''   # 0.26.10.28.7: the share's allow-list switches never come from the environment; GM-2 T3: nor the form post's (IR I1: nor record-read's; FP-P1 F-45: nor team-plan's, TPLAN; RECORDS-REPO: nor the collaborators' read, nor OTHR)
OUTREAD=''   # call-cost part 8 (§5.5): tw-outside's batched search (osr), its switch never from the environment
RESREAD=''   # FB-3 A2: results-fetch's graphql read (A1.4: closing-prs' too), its switch never from the environment
PRREAD=''   # FB-3 A1.4: pr-files' read of a pull request's files, its switch never from the environment
FOLDREAD=''   # FB-4 B1: spec-folder's read of the folder's names and ids, its switch never from the environment
STAMPREAD=''; SPF=''; SMN=''   # GM-4 K13: spec-stamp's read of the stamp file, its switch never from the environment
USERREAD=''   # SPEC-ON-GITHUB R6: hand-over's read of the one login named, its switch never from the environment
REGREAD=''   # PD §2.4: registry-sync's read of the registry issue's comments, its switch never from the environment
SPX=''   # FB-2 B1: spec-publish's flag (gref, keeperr), never from the environment
WATCHREAD=''   # EW-4.1 (ENGINEERS-WATCH): the watch read's switch, never from the environment
PAGEREAD=''   # FP-P3 R4: the round read's page read of an item's comments, its switch never from the environment
GQREAD=''   # CALL-COST §5.1 (part 2): round-read's batched graphql read (gq), its switch never from the environment
# CALL-COST §5.4 (part 8): PROBEREAD, the change probe's GET of the newest updated issue or pull request (probe, and round-read --watch's
# baseline); NOAUTH, a process that takes the sign-in as good and checks it only after one of its calls fails (auth, AUTHK): the
# probe and the wait's renewal (lock-renew --wait); READ-DELTA: DELTAREAD, the read of what changed's GET of the items updated since a
# time (dread). None from the environment
PROBEREAD=''; DELTAREAD=''; NOAUTH=''
LOOKREAD=''   # DEC-2: look-read's GET of the comments updated since a time, its switch never from the environment
SPC=''   # SPEC-ON-GITHUB part 2, R1: the one repository spcall lets a call reach, set by the arms review-*, change-*, ask-put and ask-say, and for its one GET by probe, alone, never from the environment
PKIND=''; PARENTPOST=''   # BL2-3 §5, §6: the post a create is (ghc's check and labels) and the parent's link, never from the environment
RULEREAD=''; RMN=''   # BL2-3 §4, §7: the team's rules read (rules-read, rulesq), its switch and main's commit never from the environment
# EC-6.3 (ECOSYSTEM): the hub's switches, never from the environment: HUBLIST (hub-list), HUBFETCH (hub-fetch), HUBREAD (hub-comments),
# HUBPOST (hub-comment); ECOPUB eco-propose's writes; ECOACC hub-merge's, accept's merge (EC-8.4)
HUBLIST=''; HUBFETCH=''; HUBREAD=''; HUBPOST=''; ECOPUB=''; ECOACC=''
# hubname: the hub, the vid-ecosystem block's ecosystem: (ARCHITECTURE.md), else .vid/ecosystem's hub: (the ecosystem folder);
# empty when neither names one — then no call is the hub's
hubname() { _h=''; [ ! -f ARCHITECTURE.md ] || _h=$(tr -d '\r' < ARCHITECTURE.md | sed -n '/^```vid-ecosystem[[:space:]]*$/,/^```[[:space:]]*$/p' | sed -n 's/^[[:space:]]*ecosystem:[[:space:]]*//p' | head -n 1 | sed 's/[[:space:]]*$//')
  [ -n "$_h" ] || [ ! -f .vid/ecosystem ] || _h=$(tr -d '\r' < .vid/ecosystem | sed -n 's/^hub:[[:space:]]*//p' | head -n 1 | sed 's/[[:space:]]*$//'); printf '%s\n' "$_h" | grep -E '^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$' || true; }
HUB=$(hubname)
lc() { printf '%s' "$1" | tr 'A-Z' 'a-z'; }
# hubcall <gh arguments…>: the call names the hub (an argument that is it, or an api path under repos/<hub>), letter case aside
hubcall() { [ -n "$HUB" ] || return 1; _hl=$(lc "$HUB"); for _a in "$@"; do case $(lc "$_a") in "$_hl"|"repos/$_hl/"*|"repos/$_hl?"*) return 0 ;; esac; done; return 1; }
# hubok <gh arguments…>: EC-6.3, the hub's own allow-list — every call that names the hub, each in its exact form inside its switch
hubok() { _hl=$(lc "$HUB"); hx() { [ "$(lc "${1:-}")" = "$_hl" ]; }; hn() { case ${1:-} in ''|*[!0-9]*) return 1 ;; esac; }
  case "$1 ${2:-}" in
    'repo view') [ "${HUBFETCH:-}" = yes ] && [ $# -eq 7 ] && hx "$3" && [ "$4" = --json ] && [ "$5" = url ] && [ "$6" = --jq ] && [ "$7" = .url ] || gref "gh repo view on the hub is allowed as hub-fetch's read of its address alone (EC-6.3)" ;;
    'pr comment') { [ "${HUBPOST:-}" = yes ] || [ "${ECOPUB:-}" = yes ] || [ "${ECOACC:-}" = yes ]; } && [ $# -eq 7 ] && hn "$3" && [ "$4" = --repo ] && hx "$5" && [ "$6" = --body-file ] || gref "gh pr comment on the hub is allowed in hub-comment, eco-propose and accept alone, as pr comment <n> --repo <hub> --body-file <f> (EC-6.3)" ;;
    'pr create') [ "${ECOPUB:-}" = yes ] && [ $# -eq 12 ] && [ "$3" = --repo ] && hx "$4" && [ "$5" = --head ] && case $6 in vid-eco/?*) true ;; *) false ;; esac && [ "$7" = --base ] && [ "$8" = main ] && [ "$9" = --title ] && [ "${11}" = --body-file ] || gref "gh pr create on the hub is allowed in eco-propose alone, as pr create --repo <hub> --head vid-eco/<…> --base main --title <t> --body-file <f> (EC-6.1)" ;;
    'pr merge') [ "${ECOACC:-}" = yes ] && { [ $# -eq 8 ] || { [ $# -eq 9 ] && [ "$9" = --admin ]; }; } && hn "$3" && [ "$4" = --repo ] && hx "$5" && [ "$6" = --merge ] && [ "$7" = --match-head-commit ] && [ ${#8} -eq 40 ] && case $8 in *[!0-9a-f]*) false ;; *) true ;; esac || gref "gh pr merge on the hub is allowed in accept alone, as pr merge <n> --repo <hub> --merge --match-head-commit <40 hex> [--admin] (EC-8.4)" ;;
    api\ *) _p=''; _s=''; _m=''; _fl=''; _in=''; _pg=''; for _a in "$@"; do if [ -n "$_s" ]; then [ "$_s" = X ] && _m=$_a; [ "$_s" = I ] && _in=$_a; _s=''; continue; fi
        case "$_a" in api) ;; -X) _s=X ;; --jq) _s=q ;; --input) _s=I ;; -f|-F) _s=f; _fl=1 ;; --paginate) _pg=1 ;; -*) gref "gh api on the hub does not take $_a (EC-6.3)" ;; *) [ -z "$_p" ] || gref 'gh api on the hub takes one path'; _p=$_a ;; esac; done
      [ -z "$_s" ] || gref 'gh api on the hub: an option with no value'; _gt=''; [ -z "$_fl$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } && _gt=1
      case $(lc "$_p") in
        "repos/$_hl/commits/main") [ "${HUBLIST:-}" = yes ] && [ -n "$_gt" ] && [ -z "$_pg" ] || gref "gh api on the hub's main is allowed as hub-list's GET alone (EC-3.2)" ;;
        "repos/$_hl/pulls?state=open&per_page=100") [ "${HUBLIST:-}" = yes ] && [ -n "$_gt" ] && [ -n "$_pg" ] || gref "gh api on the hub's pull requests is allowed as hub-list's GET of every page alone (EC-3.2)" ;;
        "repos/$_hl/issues/"*/comments) _q=${_p#*/issues/}; hn "${_q%/comments}" && [ "${HUBREAD:-}" = yes ] && [ -n "$_gt" ] || gref "gh api on a hub pull request's comments is allowed as hub-comments' GET alone (EC-7, EC-8)" ;;
        "repos/$_hl/git/blobs"|"repos/$_hl/git/trees"|"repos/$_hl/git/commits"|"repos/$_hl/git/refs") [ "${ECOPUB:-}" = yes ] && [ "$_m" = POST ] && [ -z "$_fl" ] && [ -n "$_in" ] || gref "gh api on the hub's git data is allowed in eco-propose alone: -X POST --input <file>, no field (EC-6.1)" ;;
        *) gref "gh api on the hub is allowed for its main, its open pull requests, a pull request's comments and eco-propose's git data alone, not '$_p' (EC-6.3)" ;;
      esac ;;
    *) gref "gh $1 ${2:-} on the hub is not on its allow-list (EC-6.3)" ;;
  esac; }
# one read a tick (R3): the same three reads as DevAgent's dm.sh next, its own copy; FP-P3 R4: each list query ends with its item's
# comment count, which the list cuts at 100 (allc reads such an item's comments whole)
RPQ='.[] | [.number, .headRefName, .isDraft, .headRefOid, ([.labels[].name] | join(",")), (.body | split("\n") | .[0]), ([.comments[].body | split("\n") | .[0]] | join("\u0001")), (([.comments[] | select(.body | startswith("vid: decision "))] | last | .body) // ""), .updatedAt, (.author.login // "-"), (.comments | length)] | @tsv'
# FB-5 C2: PBQ, one open pull request's author, commits, reviews and comments, a line each, for round-read's publish lines (pubrev)
PBQ='def l1: ((.body // "") | split("\n") | .[0] // "" | rtrimstr("\r")); ["a", (.author.login // "-")], (.commits[] | ["c", .committedDate]), (.reviews[] | ["r", (.author.login // "-"), .state, (.submittedAt // ""), l1]), (.comments[] | ["m", (.author.login // "-"), (.viewerDidAuthor // false), .createdAt, l1]) | @tsv'
RMQ='.[] | [.number, .headRefOid, (.mergeCommit.oid // "-"), (.body | split("\n") | .[0]), ([.comments[].body | split("\n") | .[0]] | join("\u0001")), (.comments | length)] | @tsv'
RIQ='.[] | [.number, ([.labels[].name] | join(",")), ([.comments[].body | split("\n") | .[0]] | join("\u0001")), .updatedAt, (.comments | length)] | @tsv'
# FP-P3 R4: allc <file> <its first lines' field> <its newest decision's field, 0 for none>: each line of a list read (RPQ, RMQ, RIQ, AQ)
# whose last field, its comment count, is the list's cap of 100 has its item's comments read whole, every page (a GET, PAGEREAD), and
# those fields taken from all of them, as the queries take them; the count field dropped from every line. A page read that fails is a
# return of 1, the item's number in AN
CPQ='.[] | [(.body | split("\n") | .[0]), (if (.body | startswith("vid: decision ")) then .body else "" end)] | @tsv'
allc() { _t=$(printf '\t'); : > "$W/ac"; while IFS= read -r _l; do _c=${_l##*"$_t"}; _r=${_l%"$_t"*}
    if [ "$_c" -ge 100 ] 2>/dev/null; then AN=${_l%%"$_t"*}; PAGEREAD=yes
      ghc api "repos/$REPO/issues/$AN/comments" --paginate --jq "$CPQ" > "$W/pc" || { PAGEREAD=''; return 1; }; PAGEREAD=''
      printf '%s\n' "$_r" | awk -F'\t' -v OFS='\t' -v f="$2" -v e="$3" -v P="$W/pc" 'BEGIN { j = ""; d = ""; k = 0
        while ((getline c < P) > 0) { sub(/\r$/, "", c); n = index(c, "\t"); h = n ? substr(c, 1, n - 1) : c; v = n ? substr(c, n + 1) : ""
          j = (k++ ? j "\001" : "") h; if (v != "") d = v } } { $f = j; if (e > 0) $e = d; print }'
    else printf '%s\n' "$_r"; fi >> "$W/ac"; done < "$1"; mv "$W/ac" "$1"; }
# EW-0 (ENGINEERS-WATCH): wsr, the search that leaves the watch issues out of a read a limit can cut (the round read, GitHub manual's
# assigned read): the watch label <prefix>watch, quoted when it holds `:`
wsr() { case ${PFX}watch in *:*) printf -- '-label:"%swatch"' "$PFX" ;; *) printf -- '-label:%swatch' "$PFX" ;; esac; }
# EW-4.1 (ENGINEERS-WATCH): the watch read, after the round read (round-read --watch, and --bodies), only while .vid/tw/settings names an
# engineer (a watcher: line) or the team lead: the open watch issues read whole, one paged GET with no search (no index lag, no limit), and
# each registered engineer's open log's comments paged. Written whole to .vid/round/watch (put), never to the read: `watch <n> <author>
# <updatedAt>` and `wbody <n> <line>` for each finding (first line `vid: watch finding`) by a registered login, `unregistered <n> <author>`
# for one by any other, `wlog <login> <stage> <card id> <fine|doubt|raised>` for each `checked:` line of a registered engineer's own log;
# the board left out. A read that fails keeps the last .vid/round/watch whole and leaves gh's words in .vid/round/watch-unread, never in the read
wenc() { printf '%s' "${PFX}watch" | sed 's/%/%25/g; s/:/%3A/g; s/ /%20/g; s/,/%2C/g'; }
wregs() { sed -n 's/^watcher:[[:space:]]*\([^|[:space:]]*\).*/\1/p; s/^team-lead:[[:space:]]*\([^[:space:]]*\).*/\1/p' .vid/tw/settings 2>/dev/null | tr 'A-Z' 'a-z' | grep . | sort -u; }
WQ='.[] | select(.pull_request == null) | . as $i | ((.body // "") | split("\n") | map(rtrimstr("\r"))) as $b | if $b[0] == "vid: watch finding" then ("watch\t\($i.number)\t\($i.user.login // "-")\t\($i.updated_at)", ($b[1:][] | "wbody\t\($i.number)\t\(.)")) elif ($b[0] | startswith("vid: watch log ")) then "log\t\($i.number)\t\($i.user.login // "-")\t\($b[0])" else empty end'
WCQ='.[] | . as $c | (.body // "") | split("\n") | .[] | rtrimstr("\r") | select(startswith("checked: ")) | "\($c.user.login // "-")\t\(.)"'
wun() { mkdir -p .vid/round; tr '\n\t' '  ' < "$W/e" | cut -c1-200 | put .vid/round/watch-unread; WATCHREAD=''; }
wread() { wregs > "$W/wr"; [ -s "$W/wr" ] || return 0; WATCHREAD=yes
  ghc api "repos/$REPO/issues?labels=$(wenc)&state=open&per_page=100" --paginate --jq "$WQ" > "$W/wi" 2> "$W/e" || { wun; return 0; }
  tr -d '\r' < "$W/wi" > "$W/wj"; : > "$W/wo"
  awk -F'\t' -v OFS='\t' 'FILENAME == ARGV[1] { R[$0] = 1; next } $1 == "watch" { ok = (tolower($3) in R); if (ok) print; else print "unregistered", $2, $3; next } $1 == "wbody" && ok' "$W/wr" "$W/wj" > "$W/wo"
  awk -F'\t' 'FILENAME == ARGV[1] { R[$0] = 1; next } $1 == "log" { split($4, w, " "); g = tolower(w[4]); if (w[5] == "stage" && (g in R) && tolower($3) == g) print $2 "\t" g "\t" w[6] }' "$W/wr" "$W/wj" > "$W/wl"
  while IFS='	' read -r n g st; do ghc api "repos/$REPO/issues/$n/comments" --paginate --jq "$WCQ" > "$W/wc" 2> "$W/e" || { wun; return 0; }
    tr -d '\r' < "$W/wc" | awk -F'\t' -v OFS='\t' -v g="$g" -v st="$st" 'tolower($1) == g { s = substr($0, length($1) + 2); s = substr(s, 10)
        if (match(s, / (fine|doubt|raised #[0-9]+)( — |$)/)) { c = substr(s, 1, RSTART - 1); v = substr(s, RSTART + 1, RLENGTH - 1); sub(/ — $/, "", v); sub(/ #[0-9]+$/, "", v); if (c != "") print "wlog", g, st, c, v } }' >> "$W/wo"; done < "$W/wl"
  mkdir -p .vid/round; put .vid/round/watch < "$W/wo"; rm -f .vid/round/watch-unread; WATCHREAD=''; }
# CALL-COST §5.1 (part 2): GitHub manual's read of the published tickets, batched. RFORM is the batched read's form, changed only when
# its queries change: a project checks the read once a form (rfdec, .vid/tw/read-form). Each query stays under GitHub's node limit of
# 500,000, each connection's first times its parents': a ticket (t) 10 assignees + 100 labels + 100 sub-issues × (1 + 10 assignees) =
# 1,210, × GQT 50 = 60,500; a node's sub-issues (s) 1,100, a pull request (p) 100 commits + 100 reviews + 100 comments = 300, a page of
# comments or reviews (c, r, m) 100, each × GQN 100, at most 110,000
RFORM=gql2; GQT=50; GQN=100; GQF=''
# gqb <kind> <list>: the query of one kind for each line of <list>, `<number>[ <cursor>]`, a number's alias <kind><number>; a cursor of
# any other letters than GitHub's is left out
gqb() { awk -v k="$1" -v o="${REPO%%/*}" -v r="${REPO#*/}" 'BEGIN { A = "assignees(first: 10) { nodes { login } }"; PI = "pageInfo { hasNextPage endCursor }"
    SN = PI " nodes { number state title body " A " subIssuesSummary { total } }"; RV = PI " nodes { author { login } state submittedAt body }"
    CM = PI " nodes { author { login } viewerDidAuthor createdAt body }"; printf "query { repository(owner: \"%s\", name: \"%s\") {", o, r }
  $1 !~ /^[0-9]+$/ { next } { af = ($2 ~ /^[A-Za-z0-9+\/=_-]+$/ ? ", after: \"" $2 "\"" : "") }
  k == "t" { printf " t%s: issue(number: %s) { number state stateReason createdAt updatedAt body %s labels(first: 100) { nodes { name } } subIssues(first: 100) { %s } }", $1, $1, A, SN }
  k == "s" { printf " s%s: issue(number: %s) { number subIssues(first: 100%s) { %s } }", $1, $1, af, SN }
  k == "o" { printf " o%s: issue(number: %s) { number state }", $1, $1 }
  k == "c" { printf " c%s: issue(number: %s) { number comments(first: 100%s) { %s nodes { body } } }", $1, $1, af, PI }
  k == "p" { printf " p%s: pullRequest(number: %s) { number author { login } commits(first: 100) { nodes { commit { committedDate } } } reviews(first: 100) { %s } comments(first: 100) { %s } }", $1, $1, RV, CM }
  k == "r" { printf " r%s: pullRequest(number: %s) { number reviews(first: 100%s) { %s } }", $1, $1, af, RV }
  k == "m" { printf " m%s: pullRequest(number: %s) { number comments(first: 100%s) { %s } }", $1, $1, af, CM }
  k == "i" { printf " i%s: issue(number: %s) { number state title body createdAt updatedAt labels(first: 100) { nodes { name } } %s comments(first: 100) { nodes { body } } parent { number } }", $1, $1, A }
  k == "q" { printf " q%s: pullRequest(number: %s) { number state headRefName isDraft headRefOid body updatedAt author { login } mergeCommit { oid } labels(first: 100) { nodes { name } } comments(first: 100) { nodes { body } } }", $1, $1 }
  END { print " } }" }' "$2"; }
# the --jq of each kind, tab-separated lines: T <n> <state> <assignees> <created> <labels> <updated> <state reason>; B <n> <a line of the
# body>; S <parent> <n> <state> <title> <assignees> <its sub-issues' count> <the test ids its body names>; C <n> <its comments' first lines, \001 between>; a pull
# request's PBQ lines with its number second (a, c, r, m); and P <n> <connection: s c r m> <true when a page follows> <its cursor>
GQP='(["P", $n, $c, .pageInfo.hasNextPage, (.pageInfo.endCursor // "")] | @tsv)'
# TIDS (SP-F75): the test ids an issue's body names, each a whole word (no letter, digit, _ or - beside it, as next.sh reads one), commas between
TIDS='([(.body // "") | splits("[^A-Za-z0-9_-]+") | select(test("^(ROW|RULE|HOS|DIF|SEAM)-[0-9]+$"))] | unique | join(","))'
GQS='(.nodes[] | ["S", $n, .number, .state, .title, ([.assignees.nodes[].login] | join(",")), (.subIssuesSummary.total // -1), '"$TIDS"'] | @tsv)'
gqj() { case $1 in
    t) printf '%s' '.data.repository[] | select(. != null) | .number as $n | (["T", $n, .state, ([.assignees.nodes[].login] | join(",")), .createdAt, ([.labels.nodes[].name] | join(",")), .updatedAt, (.stateReason // "")] | @tsv), ((.body // "") | split("\n")[] | "B\t\($n)\t\(.)"), (.subIssues | "s" as $c | '"$GQP, $GQS)" ;;
    s) printf '%s' '.data.repository[] | select(. != null) | .number as $n | .subIssues | "s" as $c | '"$GQP, $GQS" ;;
    o) printf '%s' '.data.repository[] | select(. != null) | ["O", .number, .state] | @tsv' ;;   # call-cost part 8 (§5.5): tw-outside's states, O <n> <state>
    # READ-DELTA: an issue read again, M <n> <state> <parent, 0 for none> <assignees> <1 when it has the watch label, else 0> <created>,
    # then its open list's line (R, as RIQ
    # makes it) and its assigned list's (Q, as AQB makes them); a pull request, N <n> <state> <head branch>, then, open, its line (O, RPQ)
    i) printf '%s' '[.data.repository[] | select(. != null) | {number, state, title, body, createdAt, updatedAt, labels: .labels.nodes, assignees: .assignees.nodes, comments: .comments.nodes, parent: (.parent.number // 0)}] as $a | ($a[] | ["M", .number, .state, .parent, ([.assignees[].login] | join(",")), (if ([.labels[].name] | index('"$(jstr "${PFX}watch")"')) != null then 1 else 0 end), .createdAt] | @tsv), (($a | '"$RIQ"') | "R\t" + .), (($a | '"$AQB"') | "Q\t" + .)' ;;
    q) printf '%s' '[.data.repository[] | select(. != null) | {number, state, headRefName, isDraft, headRefOid, body, updatedAt, author, mergeCommit, labels: .labels.nodes, comments: .comments.nodes}] as $a | ($a[] | ["N", .number, .state, .headRefName] | @tsv), (($a | map(select(.state == "OPEN")) | '"$RPQ"') | "O\t" + .)' ;;
    c) printf '%s' '.data.repository[] | select(. != null) | .number as $n | .comments | "c" as $c | '"$GQP"', (["C", $n, ([.nodes[].body | split("\n") | .[0]] | join("\u0001"))] | @tsv)' ;;
    *) printf '%s' 'def l1: ((.body // "") | split("\n") | .[0] // "" | rtrimstr("\r")); .data.repository[] | select(. != null) | .number as $n | (if has("author") then (["a", $n, (.author.login // "-")] | @tsv) else empty end), ((.commits.nodes // [])[] | ["c", $n, .commit.committedDate] | @tsv), (if .reviews then (.reviews | "r" as $c | '"$GQP"', (.nodes[] | ["r", $n, (.author.login // "-"), .state, (.submittedAt // ""), l1] | @tsv)) else empty end), (if .comments then (.comments | "m" as $c | '"$GQP"', (.nodes[] | ["m", $n, (.author.login // "-"), (.viewerDidAuthor // false), .createdAt, l1] | @tsv)) else empty end)' ;;
  esac; }
# gq <kind> <list> <out>: the queries of one kind for the numbers of <list>, GQT (tickets) or GQN of them a query, each through ghc under
# GQREAD; the --jq's lines appended to <out>, carriage returns dropped. A number GitHub answers with an error (an issue gone or moved, a
# number no issue holds) is its own: `<number> TAB <gh's words>` in $W/gqx, and the rest of its query asked again without it. A query
# GitHub refuses whole makes each of its numbers so; one with no answer at all (the network, GitHub down) too, and sets GQF
gq() { _gz=$GQN; case $1 in t|o) _gz=$GQT ;; esac; : > "$W/gqx"; rm -f "$W"/gqc.*; [ -s "$2" ] || return 0; split -l "$_gz" "$2" "$W/gqc."
  for _gc in "$W"/gqc.*; do while [ -s "$_gc" ]; do gqb "$1" "$_gc" > "$W/gq.q"; _gr=0; GQREAD=yes
      ghc api graphql -F query=@"$W/gq.q" --jq "$(gqj "$1")" > "$W/gq.o" 2> "$W/gq.e" || _gr=$?; GQREAD=''
      if [ "$_gr" = 0 ]; then tr -d '\r' < "$W/gq.o" >> "$3"; break; fi
      GW=$(tr '\n\t' '  ' < "$W/gq.e" | cut -c1-200); export GW
      if grep -q '"errors"' "$W/gq.o"; then
        grep -oE '"path": *\[ *"repository", *"[a-z][0-9]+"' "$W/gq.o" | grep -oE '[0-9]+"$' | tr -d '"' | sort -u > "$W/gqn" || :
        awk 'FILENAME == ARGV[1] { X[$1] = 1; next } !($1 in X)' "$W/gqn" "$_gc" > "$W/gqr"
        if [ -s "$W/gqn" ] && [ -s "$W/gqr" ] && [ "$(grep -c . "$W/gqr")" -lt "$(grep -c . "$_gc")" ]; then
          awk 'FILENAME == ARGV[1] { X[$1] = 1; next } ($1 in X) { print $1 "\t" ENVIRON["GW"] }' "$W/gqn" "$_gc" >> "$W/gqx"; mv "$W/gqr" "$_gc"; continue; fi
      else GQF=1; printf 'the batched read had no answer: %s\n' "$GW" >> "$W/rwhy"; fi
      awk '{ print $1 "\t" ENVIRON["GW"] }' "$_gc" >> "$W/gqx"; break; done; done; rm -f "$W"/gqc.*; }
# gqall <kind> <list> <out>: gq, then each continuation page its lines name (a P line ending true), all items of one connection
# together a query, until no page is left; every failed number in $W/gqf, `<kind> TAB <number> TAB <gh's words>`
gqall() { : > "$W/gqf"; rm -f "$W"/gqL.*; cp "$2" "$W/gqL.$1"; printf '%s\n' "$1" > "$W/gqk"
  while [ -s "$W/gqk" ]; do _gk=$(sed -n 1p "$W/gqk"); sed 1d "$W/gqk" > "$W/gqk2"; mv "$W/gqk2" "$W/gqk"
    : > "$W/gqa"; gq "$_gk" "$W/gqL.$_gk" "$W/gqa"; rm -f "$W/gqL.$_gk"; sed "s/^/$_gk	/" "$W/gqx" >> "$W/gqf"; cat "$W/gqa" >> "$3"
    awk -F'\t' -v D="$W/gqL." '$1 == "P" && $4 == "true" { print $2 " " $5 >> (D $3) }' "$W/gqa"
    for _x in s c r m; do if [ -s "$W/gqL.$_x" ] && ! grep -qx "$_x" "$W/gqk"; then echo "$_x" >> "$W/gqk"; fi; done; done; }
# osr <list> <out> (call-cost part 8, §5.5): tw-outside's searches, OSZ numbers a query (GitHub limits a search's length), each its own
# alias x<n> holding today's search (the merged pull requests of the code repository whose body names "ticket: #<n>", the first 100),
# under OUTREAD: `x <n>` for each search read, `m <n> <p> <its body's first line>` for each pull request it found, in GitHub's order. A
# number GitHub answers with an error is its own (`<number> TAB <gh's words>` in $W/osx) and the rest of its query asked again without
# it; a query with no answer, or refused whole, makes each of its numbers so
OSZ=20; OSJ='.data | to_entries[] | (.key | ltrimstr("x")) as $n | (["x", $n] | @tsv), ((.value.nodes // [])[] | select(.number != null) | ["m", $n, .number, ((.body // "") | split("\n") | .[0])] | @tsv)'
osr() { : > "$2"; : > "$W/osx"; rm -f "$W"/osc.*; [ -s "$1" ] || return 0; split -l "$OSZ" "$1" "$W/osc."
  for _oc in "$W"/osc.*; do while [ -s "$_oc" ]; do
      awk -v R="$REPO" 'BEGIN { printf "query {" } $1 ~ /^[0-9]+$/ { printf " x%s: search(query: \"repo:%s is:pr is:merged \\\"ticket: #%s\\\" in:body\", type: ISSUE, first: 100) { nodes { ... on PullRequest { number body } } }", $1, R, $1 } END { print " }" }' "$_oc" > "$W/os.q"
      _or=0; OUTREAD=yes; ghc api graphql -F query=@"$W/os.q" --jq "$OSJ" > "$W/os.o" 2> "$W/os.e" || _or=$?; OUTREAD=''
      if [ "$_or" = 0 ]; then tr -d '\r' < "$W/os.o" >> "$2"; break; fi
      OW=$(tr '\n\t' '  ' < "$W/os.e" | cut -c1-200); export OW
      grep -oE '"path": *\[ *"x[0-9]+"' "$W/os.o" | grep -oE '[0-9]+"$' | tr -d '"' | sort -u > "$W/osn" || :
      awk 'FILENAME == ARGV[1] { X[$1] = 1; next } !($1 in X)' "$W/osn" "$_oc" > "$W/osr"
      if [ -s "$W/osn" ] && [ "$(grep -c . "$W/osr")" -lt "$(grep -c . "$_oc")" ]; then
        awk 'FILENAME == ARGV[1] { X[$1] = 1; next } ($1 in X) { print $1 "\t" ENVIRON["OW"] }' "$W/osn" "$_oc" >> "$W/osx"; mv "$W/osr" "$_oc"; continue; fi
      awk '{ print $1 "\t" ENVIRON["OW"] }' "$_oc" >> "$W/osx"; break; done; done; rm -f "$W"/osc.*; }
# bfs <roots> <seen> <out> <old|new>: the sub-issues under the roots (a number a line, in order), breadth first, a level at a time, as
# one queue gives them (round-read --bodies): `sub <ticket> <parent> <child> <state> <assignees> <title>[ <the test ids
# its body names, commas between>]` a line, each node once, a node
# in <seen> (the published tickets read elsewhere) not again. old: a GET of each node's sub-issues, leaves too, `unread sub <node>`
# when one fails. new: the roots' first pages from $W/nS (the ticket query's S lines) and $W/nT's failures, each deeper node's in one
# query a level (gqall s), a node its parent counts no sub-issue of not read; a node whose read fails, `unread sub <node>`
bfs() { awk '{ print $1 " " $1 }' "$1" > "$W/bq"; cp "$2" "$W/bs"; : > "$3"; _bl=0
  if [ "$4" = new ]; then cp "$W/nS" "$W/bd"; awk -F'\t' -v OFS='\t' '$1 == "t" || $1 == "s" { print $2, $3 }' "$W/nF" > "$W/bf"; cp "$1" "$W/bk"; else : > "$W/bd"; : > "$W/bf"; : > "$W/bk"; fi
  while [ -s "$W/bq" ]; do
    awk 'FILENAME == ARGV[1] { S[$0] = 1; next } !($2 in S) { S[$2] = 1; print }' "$W/bs" "$W/bq" > "$W/bl"; cut -d' ' -f2 "$W/bl" >> "$W/bs"
    if [ "$4" = new ]; then
      # the nodes of this level not read yet and counted with sub-issues by their parent's read
      awk -F'\t' 'FILENAME == ARGV[1] { K[$1] = 1; next } FILENAME == ARGV[2] { if ($1 == "S") N[$3] = $7; next } { split($0, e, " "); x = e[2] } !(x in K) && N[x] != 0 && N[x] != "" { print x }' "$W/bk" "$W/bd" "$W/bl" > "$W/bn"
      if [ -s "$W/bn" ]; then gqall s "$W/bn" "$W/bd"; awk -F'\t' -v OFS='\t' '{ print $2, $3 }' "$W/gqf" >> "$W/bf"; cat "$W/bn" >> "$W/bk"; fi
    else : > "$W/bd"; for p in $(cut -d" " -f2 "$W/bl"); do
        if ghc api "repos/$REPO/issues/$p/sub_issues" --paginate --jq "$SQ" > "$W/bs1" 2> "$W/e"; then tr -d '\r' < "$W/bs1" | awk -F'\t' -v OFS='\t' -v p="$p" 'NF { print "S", p, $1, toupper($2), $3, $4, -1, $5 }' >> "$W/bd"
        else printf '%s\t%s\n' "$p" "$(tr '\n\t' '  ' < "$W/e" | cut -c1-200)" >> "$W/bf"; fi; done; fi
    awk -F'\t' -v OFS='\t' -v B="$W/bl" -v F="$W/bf" -v Q="$W/bq" -v O="$3" 'FILENAME == ARGV[1] { if ($1 == "S" && !(($2, $3) in D)) { D[$2, $3] = 1; C[$2] = C[$2] (C[$2] == "" ? "" : SUBSEP) $3; L[$2, $3] = toupper($4) "\t" ($6 == "" ? "-" : $6) "\t" $5 ($8 == "" ? "" : "\t" $8) } next }
      END { while ((getline l < F) > 0) { i = index(l, "\t"); X[substr(l, 1, i - 1)] = substr(l, i + 1) } printf "" > Q
        while ((getline l < B) > 0) { split(l, e, " "); r = e[1]; p = e[2]
          if (p in X) { print "unread", "sub", p, X[p] >> O; continue }
          m = split(C[p], c, SUBSEP); for (i = 1; i <= m; i++) { print "sub", r, p, c[i], L[p, c[i]] >> O; print r " " c[i] > Q } } }' "$W/bd"; done; }
# the ticket part of the read (round-read --bodies): for each ticket of <list>, in order, `ticket <n> <state> <assignees> <created at>`;
# FB-6 A1.1, for one closed on GitHub as completed, not accepted (.vid/decide/merges) and with no issue line in <the round read's lines>,
# `issue <n> <labels> <comment heads, \001 between> <updated>`; then `body <n> <line>`, its blank lines at the end left out. A view that
# fails is `unread ticket|closed|body <n> <gh's words>`. tko <list> <round read> <out> [<scoped>], today's form, a view each:
# with <scoped>, an open ticket's own issue line too, in $W/til (a ticket the scoped read re-reads); tkn the same from the batched queries
TQ='[.state, ([.assignees[].login] | join(",")), .createdAt] | @tsv'; SQ='.[] | [.number, .state, .title, ([.assignees[].login] | join(",")), '"$TIDS"'] | @tsv'
CQ='[([.labels[].name] | join(",")), ([.comments[].body | split("\n") | .[0]] | join("\u0001")), .updatedAt, (.stateReason // "")] | @tsv'
ncl() { [ "$1" = CLOSED ] && ! awk -F'\t' -v n="$2" '$2 == n && $4 != "" { f = 1 } END { exit !f }' .vid/decide/merges 2>/dev/null && ! awk -F'\t' -v n="$2" '$1 == "issue" && $2 == n { f = 1 } END { exit !f }' "$3"; }
tko() { : > "$3"; : > "$W/til"; for n in $(cat "$1"); do
    if ghc issue view "$n" -R "$REPO" --json state,assignees,createdAt --jq "$TQ" > "$W/t" 2> "$W/e"; then tr -d '\r' < "$W/t" | awk -F'\t' -v OFS='\t' -v n="$n" 'NR == 1 { print "ticket", n, $1, ($2 == "" ? "-" : $2), $3 }' > "$W/t1"; cat "$W/t1" >> "$3"; else un ticket "$n" >> "$3"; continue; fi
    _ts=$(cut -f3 "$W/t1"); if ncl "$_ts" "$n" "$2" || { [ -n "${4:-}" ] && [ "$_ts" = OPEN ]; }; then
      if ghc issue view "$n" -R "$REPO" --json labels,comments,updatedAt,stateReason --jq "$CQ" > "$W/t" 2> "$W/e"; then
        if [ "$_ts" = OPEN ]; then tr -d '\r' < "$W/t" | awk -F'\t' -v OFS='\t' -v n="$n" 'NR == 1 { print "issue", n, $1, $2, $3 }' >> "$W/til"
        else tr -d '\r' < "$W/t" | awk -F'\t' -v OFS='\t' -v n="$n" 'NR == 1 && $4 == "COMPLETED" { print "issue", n, $1, $2, $3 }' >> "$3"; fi
      elif [ "$_ts" = OPEN ]; then un issue "$n" >> "$W/til"; else un closed "$n" >> "$3"; fi; fi
    if ghc issue view "$n" -R "$REPO" --json body --jq .body > "$W/t" 2> "$W/e"; then tr -d '\r' < "$W/t" | awk -v n="$n" '{ L[NR] = $0 } END { while (NR > 0 && L[NR] == "") NR--; for (i = 1; i <= NR; i++) print "body\t" n "\t" L[i] }' >> "$3"; else un body "$n" >> "$3"; fi; done; }
# tkn: the tickets of <list> in GQT a query (gqall t: $W/nT, $W/nB, $W/nS, failures $W/nF), then the comments of each that needs them,
# every page (gqall c), in one query a page
tkn() { : > "$W/nA"; gqall t "$1" "$W/nA"; cp "$W/gqf" "$W/nF"; grep '^T	' "$W/nA" > "$W/nT" || :; grep '^B	' "$W/nA" > "$W/nB" || :; grep '^S	' "$W/nA" > "$W/nS" || :
  : > "$W/ncn"; while IFS='	' read -r _x n _ts _r; do if ncl "$_ts" "$n" "$2" || { [ -n "${4:-}" ] && [ "$_ts" = OPEN ]; }; then echo "$n" >> "$W/ncn"; fi; done < "$W/nT"
  : > "$W/nC"; : > "$W/nCF"; if [ -s "$W/ncn" ]; then gqall c "$W/ncn" "$W/nC"; awk -F'\t' -v OFS='\t' '{ print $2, $3 }' "$W/gqf" > "$W/nCF"; fi
  : > "$3"; : > "$W/til"; awk -F'\t' -v OFS='\t' -v L="$1" -v T="$W/nT" -v B="$W/nB" -v C="$W/nC" -v CF="$W/nCF" -v F="$W/nF" -v NC="$W/ncn" -v IL="$W/til" '
    BEGIN { while ((getline l < T) > 0) { split(l, x, "\t"); t[x[2]] = l } while ((getline l < NC) > 0) nc[l] = 1
      while ((getline l < F) > 0) { split(l, x, "\t"); if (x[1] == "t") f[x[2]] = substr(l, length(x[1] x[2]) + 3) }
      while ((getline l < CF) > 0) { i = index(l, "\t"); cf[substr(l, 1, i - 1)] = substr(l, i + 1) }
      while ((getline l < C) > 0) { split(l, x, "\t"); if (x[1] == "C") { if (x[2] in h) h[x[2]] = h[x[2]] "\001" x[3]; else h[x[2]] = x[3] } }
      while ((getline l < B) > 0) { split(l, x, "\t"); b[x[2], ++nb[x[2]]] = substr(l, length(x[1] x[2]) + 3) }
      while ((getline n < L) > 0) {
        if (n in f) { print "unread", "ticket", n, f[n]; continue }
        if (!(n in t)) { print "unread", "ticket", n, "GitHub gave nothing of it"; continue }
        split(t[n], x, "\t"); print "ticket", n, x[3], (x[4] == "" ? "-" : x[4]), x[5]
        if (n in nc) { if (x[3] == "OPEN") { if (n in cf) print "unread", "issue", n, cf[n] > IL; else print "issue", n, x[6], h[n], x[7] > IL }
          else if (n in cf) print "unread", "closed", n, cf[n]; else if (x[8] == "COMPLETED") print "issue", n, x[6], h[n], x[7] }
        m = nb[n] + 0; while (m > 0 && b[n, m] == "") m--; for (i = 1; i <= m; i++) print "body", n, b[n, i] } }' >> "$3"; }
# the assigned part: `assigned <n> <labels> <comment first lines, \001 between> <title>` and `abody <n> <line>` for each open issue
# assigned to the owner (gh's @me), the watch issues left out; asg <old|new> <out>: old, the list and a body view each; new, the
# bodies in the list call
AQ='.[] | [.number, ([.labels[].name] | join(",")), ([.comments[].body | split("\n") | .[0]] | join("\u0001")), .title, (.comments | length)] | @tsv'   # FP-P3 R4: and its comment count
AQB='.[] | ([.number, ([.labels[].name] | join(",")), ([.comments[].body | split("\n") | .[0]] | join("\u0001")), .title, (.comments | length)] | @tsv), (.number as $n | (.body // "") | split("\n")[] | "\u0002\t\($n)\t\(.)")'   # CALL-COST §5.1: and its body, a line each
asg() { _al=${VID_ASSIGNED_LIMIT:-1000}; : > "$2"; _aq=$AQ; _af=number,labels,comments,title; [ "$1" = old ] || { _aq=$AQB; _af=$_af,body; }   # a list as long as the limit may be cut, and says so, as oprs does
  if ghc issue list -R "$REPO" --assignee @me --state open --limit "$_al" --search "$(wsr)" --json "$_af" --jq "$_aq" > "$W/a" 2> "$W/e"; then
    tr -d '\r' < "$W/a" > "$W/a0"; _x2=$(printf '\002'); grep -v "^$_x2" "$W/a0" > "$W/a1" || :; grep "^$_x2" "$W/a0" > "$W/ab0" || :
    [ "$(grep -c . "$W/a1")" -lt "$_al" ] || printf 'unread\tassigned\t-\t%s or more open issues are assigned to the owner: the list may be cut\n' "$_al" >> "$2"
    allc "$W/a1" 3 0 2> "$W/e" || { un assigned "$AN" >> "$2"; sed 's/	[^	]*$//' "$W/a1" > "$W/ac"; mv "$W/ac" "$W/a1"; }   # FP-P3 R4: every page of an item at the cap; one that fails, the list as read
    for n in $(cut -f1 "$W/a1"); do awk -F'\t' -v OFS='\t' -v n="$n" '$1 == n { print "assigned", n, ($2 == "" ? "-" : $2), ($3 == "" ? "-" : $3), $4; exit }' "$W/a1" >> "$2"
      if [ "$1" = new ]; then awk -F'\t' -v n="$n" '$2 == n { L[++k] = substr($0, length($1 $2) + 3) } END { while (k > 0 && L[k] == "") k--; for (i = 1; i <= k; i++) print "abody\t" n "\t" L[i] }' "$W/ab0" >> "$2"
      elif ghc issue view "$n" -R "$REPO" --json body --jq .body > "$W/ab" 2> "$W/e"; then tr -d '\r' < "$W/ab" | awk -v n="$n" '{ L[NR] = $0 } END { while (NR > 0 && L[NR] == "") NR--; for (i = 1; i <= NR; i++) print "abody\t" n "\t" L[i] }' >> "$2"; else un abody "$n" >> "$2"; fi; done
  else un assigned - >> "$2"; echo 'the assigned issues could not be listed' >> "$W/rwhy"; fi; }
# pviews <old|new> <out>: the publish lines (FB-5 C2) of each open pull request pubprs names; old, one pr view each; new, one query of all
pviews() { : > "$2"; pubprs > "$W/pp"; [ -s "$W/pp" ] || return 0
  if [ "$1" = old ]; then for n in $(cat "$W/pp"); do if ghc pr view "$n" -R "$REPO" --json author,commits,reviews,comments --jq "$PBQ" > "$W/pv" 2> "$W/e"; then pubrev "$n" < "$W/pv" >> "$2"
      else printf 'publish\t%s\tunread\t%s\n' "$n" "$(tr '\n\t' '  ' < "$W/e" | cut -c1-200)" >> "$2"; fi; done; return 0; fi
  : > "$W/pq"; gqall p "$W/pp" "$W/pq"; for n in $(cat "$W/pp"); do
    _pf=$(awk -F'\t' -v n="$n" '$2 == n { print $3; exit }' "$W/gqf"); if [ -n "$_pf" ]; then printf 'publish\t%s\tunread\t%s\n' "$n" "$_pf" >> "$2"; continue; fi
    awk -F'\t' -v OFS='\t' -v n="$n" '$2 == n && $1 != "P" { $2 = ""; sub(/\t\t/, "\t"); print }' "$W/pq" | pubrev "$n" >> "$2"; done; }
# rfdec [--bodies]: the read's form for this read, from .vid/tw/read-form (`<form> same|differs|unsettled <tries> <time>`): new, the
# batched read; old, today's (it differed, or three checks did not settle); check, the read checked (no record of this form, or one not
# settled in fewer than three tries; RFT the tries made). A record of <form>p is a check that compared the pull requests alone (a read
# without the tickets, GitHub auto's): it stands for such a read, and a read with the tickets checks again
rfdec() { RFM=check; RFT=0; _rl=$(sed -n 1p .vid/tw/read-form 2>/dev/null); _rf=$(printf '%s\n' "$_rl" | awk '{ print $1 }')
  [ "$_rf" = "$RFORM" ] || { [ "${1:-}" != --bodies ] && [ "$_rf" = "${RFORM}p" ]; } || return 0
  case $(printf '%s\n' "$_rl" | awk '{ print $2 }') in same) RFM=new ;; differs) RFM=old ;; unsettled) RFT=$(printf '%s\n' "$_rl" | awk '$3 ~ /^[0-9]+$/ { print $3 }'); RFT=${RFT:-0}; [ "$RFT" -lt 3 ] || RFM=old ;; esac; }
# rfsay <line>…: the check's lines, said on stderr and, in GitHub manual, kept in .vid/tw/read-said for the call to print once
# (next-move.sh call, next.sh read)
rfsay() { cat "$W/rsay" >&2; ! manual || { mkdir -p .vid/tw; cat "$W/rsay" >> .vid/tw/read-said; }; }
# rfcmp <b1> <old> <b2>: the check (§5.1, the owner's answer to Q3 (c)), item by item over the lines the batched queries make: a ticket
# (its ticket, issue, body and unread lines), a sub-issue (its sub line, and a node's unread sub), an assigned issue, a viewed pull
# request; an unread line compared by its part and number alone. An item the two batched reads give differently (GitHub changed it during
# the check) is left out, and one today's read could not read while the batched one could, and with a node of a tree so, every node
# under it; nine in ten compared and no read failed whole: same, or differs (every differing item's lines, old and new, in
# .vid/tw/read-check); else not settled, at most three tries a form
rfcmp() { mkdir -p .vid/tw; awk -F'\t' -v R1="$GQF1" -v R2="$GQF2" -v DF="$W/rdif" '
  function key(l,  x) { split(l, x, "\t"); if (x[1] == "ticket" || x[1] == "issue" || x[1] == "body") return "ticket #" x[2]; if (x[1] == "sub") return "sub-issue #" x[4]
    if (x[1] == "assigned" || x[1] == "abody") return "assigned #" x[2]; if (x[1] == "publish") return "pull request #" x[2]
    if (x[1] == "unread") { if (x[2] ~ /^(ticket|closed|body)$/) return "ticket #" x[3]; if (x[2] == "sub") return "sub-issue #" x[3]; if (x[2] ~ /^(assigned|abody)$/) return (x[3] == "-" ? "!" : "assigned #" x[3]) } return "" }
  function msk(l,  x) { split(l, x, "\t"); if (x[1] == "unread" || (x[1] == "publish" && x[3] == "unread")) return x[1] "\t" x[2] "\t" x[3]; return l }
  function unr(l,  x) { split(l, x, "\t"); return x[1] == "unread" || (x[1] == "publish" && x[3] == "unread") }
  function under(k,  x, s) { if (substr(k, 1, 11) != "sub-issue #") return 0; x = substr(k, 12); for (s = 0; s < 1000 && (x in PA); s++) { x = PA[x]; if (x in FO) return 1 } return 0 }
  FILENAME == ARGV[1] { t = 1 } FILENAME == ARGV[2] { t = 2 } FILENAME == ARGV[3] { t = 3 } { k = key($0); if (k == "") next; if (k == "!") { W = 1; next } if (!(k in K)) { K[k] = 1; O[++n] = k } V[t, k] = V[t, k] msk($0) "\n"; R[t, k] = R[t, k] $0 "\n"; if (unr($0)) U[t, k] = 1
    if ($1 == "sub" && t != 2) PA[$4] = $3 }
  END { for (i = 1; i <= n; i++) { k = O[i]; if (substr(k, 1, 11) == "sub-issue #" && U[2, k] && !U[1, k]) FO[substr(k, 12)] = 1 }
    for (i = 1; i <= n; i++) { k = O[i]; if (V[1, k] != V[3, k] || (U[2, k] && !U[1, k]) || under(k)) { lo++; continue } c++
      if (V[1, k] != V[2, k]) { d++; m = split(R[2, k], a, "\n"); for (j = 1; j < m; j++) print k "\told\t" a[j] > DF; m = split(R[1, k], a, "\n"); for (j = 1; j < m; j++) print k "\tnew\t" a[j] > DF } }
    print n + 0, c + 0, d + 0, lo + 0, (W || R1 || R2) ? 1 : 0 }' "$1" "$2" "$3" > "$W/rres"; }
# rfrec: the check's result recorded and said: <items> <compared> <differing> <left out> <a read failed whole>. A read with the
# tickets and none published records nothing (the ticket queries not yet compared); one without them records <form>p
rfrec() { IFS=' ' read -r _ri _rc _rd _rl _rw < "$W/rres"; [ "$_ri" != 0 ] || [ "$_rw" != 0 ] || return 0   # nothing to compare: no check made
  _rg=$RFORM; if [ -z "$BOD" ]; then _rg=${RFORM}p; elif [ ! -s "$W/pn" ]; then return 0; fi
  _rn=$(now); if [ "$_rw" = 0 ] && [ $((_rc * 10)) -ge $((_ri * 9)) ]; then
    if [ "$_rd" = 0 ]; then printf '%s same %s %s\n' "$_rg" $((RFT + 1)) "$_rn" | put .vid/tw/read-form; return 0; fi
    put .vid/tw/read-check < "$W/rdif"; printf '%s differs %s %s\n' "$_rg" $((RFT + 1)) "$_rn" | put .vid/tw/read-form
    _rk=$(cut -f1 "$W/rdif" | sort -u | grep -c .)
    { echo "read check: the new GitHub read differed from the old one on $_rk items; ViD keeps the old read — every difference in .vid/tw/read-check"
      awk -F'\t' '!($1 in S) { S[$1] = 1; if (++k <= 3) print "    " $1 ": " $2 " " substr($3, 1, 120) }' "$W/rdif"; } > "$W/rsay"; rfsay; return 0; fi
  _rt=$((RFT + 1)); printf '%s unsettled %s %s\n' "$_rg" "$_rt" "$_rn" | put .vid/tw/read-form; [ "$_rt" -ge 3 ] || return 0
  if [ "$_rw" != 0 ]; then _ry="a read failed: $(sed -n 1p "$W/rwhy")"; else _ry="$_rc of $_ri items compared"; fi
  echo "read check: not settled in 3 tries ($_ry); ViD keeps the old read" > "$W/rsay"; rfsay; }
un() { printf 'unread\t%s\t%s\t%s\n' "$1" "$2" "$(tr '\n\t' '  ' < "$W/e" | cut -c1-200)"; }
# plists [scoped]: the round read's lists (open and merged pull requests, open issues), their lines on stdout, a list that fails a refusal
# (gref); scoped (§5.3), the two pull-request lists alone. ptail: main and the report branches (v0.26.10.28.2, .28.6)
plists() { ghc pr list -R "$REPO" --state open --limit 200 --json number,headRefName,isDraft,headRefOid,labels,body,comments,updatedAt,author --jq "$RPQ" > "$W/o" || gref 'the open pull requests could not be read'
  pmerged
  : > "$W/i"; [ "${1:-}" = scoped ] || ghc issue list -R "$REPO" --state open --limit 1000 --search "$(wsr)" --json number,labels,comments,updatedAt --jq "$RIQ" > "$W/i" || gref 'the open issues could not be read'   # EW-0: the watch issues left out
  # FP-P3 R4: an item whose list holds 100 comments, the cap, has all of them read, every page; a page read that fails fails the read
  allc "$W/o" 7 8 && allc "$W/m" 5 0 && allc "$W/i" 3 0 || gref "the comments of #$AN could not be read"
  pfo < "$W/o"; pfm < "$W/m"; sed 's/^/issue	/' "$W/i"; }
# pmerged: the merged pull requests' list, newest updated first, into $W/m, as long as the records need (GM-4 E5: unit-merges counts);
# pfo and pfm: the open and the merged lines of the read, from the lists' lines (each item's own fields alone)
pmerged() { L=20; while :; do ghc pr list -R "$REPO" --state merged --limit "$L" --search 'sort:updated-desc' --json number,headRefOid,mergeCommit,body,comments --jq "$RMQ" > "$W/m" || gref 'the merged pull requests could not be read'
    [ "$(grep -c . "$W/m")" -ge "$L" ] || break; ! { cat .vid/decide/merged-prs 2>/dev/null; cut -f1 .vid/decide/unit-merges 2>/dev/null; } | grep -qx "$(tail -n 1 "$W/m" | cut -f1)" || break; L=$((L * 10)); done; }
pfo() { awk -F'\t' -v OFS='\t' '{ t = $6; sub(/^ticket: #/, "", t); sub(/[^0-9].*$/, "", t); if (t == "") t = "-"; n = split($7, c, "\001"); d = 0; e = 0; for (i = 1; i <= n; i++) { if (c[i] == "vid: decide " $4) d = i; if (c[i] == "vid: decision " $4) e = i } print "open", $1, t, $4, $3, $5, d, e, $9, $7, ($10 == "" ? "-" : $10) }'; }
pfm() { awk -F'\t' -v OFS='\t' '{ t = $4; sub(/^ticket: #/, "", t); sub(/[^0-9].*$/, "", t); print "merged", $1, (t == "" ? "-" : t), $2, $3, $5 }'; }
ptail() { # v0.26.10.28.2 (R4): main <the code repository's main, none or absent>; a failed read gives the last one read, so it changes nothing
  # its address kept in .vid/round/code-url, so a tick stays four gh calls; a failed read drops it, and the next read asks gh again
  mkdir -p .vid/round; CU=$(sed -n "s|^$REPO ||p" .vid/round/code-url 2>/dev/null | head -n 1); [ -n "$CU" ] || { CU=$(rurl "$REPO" 2>/dev/null) && [ -n "$CU" ] && echo "$REPO $CU" > .vid/round/code-url || CU=''; }   # keyed by repo
  # v0.26.10.28.6 (R3): result <id> <commit> for each vid-results/* branch, from the same ls-remote, so the round's wait sees a report with no
  # other change; a failed read gives the last list read, as main does
  if [ -n "$CU" ] && codemain "$CU" > "$W/cm"; then put .vid/round/code-main < "$W/cm"; awk '$2 ~ /^refs\/heads\/vid-results\// { sub(/^refs\/heads\/vid-results\//, "", $2); print $2 "\t" $1 }' "$W/lsr" | sort > "$W/cr"; put .vid/round/code-results < "$W/cr"; else rm -f .vid/round/code-url; fi
  [ ! -s .vid/round/code-main ] || printf 'main\t%s\n' "$(cat .vid/round/code-main)"; [ ! -s .vid/round/code-results ] || sed 's/^/result	/' .vid/round/code-results; }
# CALL-COST §5.4 (part 8), the wait's change probe: PROBEQ, its query of the code repository's issues and pull requests, the newest updated
# one (as watch.sh's views key); pitem, its line `item <n> <updated>` (an empty repository's two fields empty); pkey <git ls-remote --heads
# lines>, main and the reports as ptail reads them: `main <commit|none|absent>`, then `result <id> <commit>` a report branch, sorted;
# pbase, the step's read's (round-read --watch): its GET before the read and ptail's main and reports, in .vid/round/probe, none when
# either read failed, so the wait's first tick compares with what the step's read saw and reads whole when it cannot
PROBEQ='state=all&sort=updated&direction=desc&per_page=1'
pitem() { PROBEREAD=yes; _pi=0; ghc api "repos/$REPO/issues?$PROBEQ" --jq '.[0] | ["item", ((.number // "") | tostring), (.updated_at // "")] | @tsv' || _pi=$?; PROBEREAD=''; return "$_pi"; }
pkey() { awk -v R="$W/pkr" '$2 == "refs/heads/main" && m == "" { m = $1 } $2 ~ /^refs\/heads\// { h = 1 } $2 ~ /^refs\/heads\/vid-results\// { sub(/^refs\/heads\/vid-results\//, "", $2); print $2 "\t" $1 > R }
    END { close(R); print "main\t" (m != "" ? m : h ? "absent" : "none") }' "$1"; [ ! -s "$W/pkr" ] || sort "$W/pkr" | sed 's/^/result	/'; rm -f "$W/pkr"; }
pbase() { if [ -s "$W/pbi" ] && [ -s .vid/round/code-url ] && [ -s .vid/round/code-main ]; then
    { cat "$W/pbi"; printf 'main\t%s\n' "$(cat .vid/round/code-main)"; [ ! -s .vid/round/code-results ] || sed 's/^/result	/' .vid/round/code-results; } | put .vid/round/probe
  else rm -f .vid/round/probe; fi; }
# CALL-COST §5.3: rscope_ok, a scoped read asked (VID_READ_TICKETS, `<n> …` or `-`: tw-hand's read before an act inside a /vid next call,
# next-move.sh's read after a move posts) with the call's read there to merge into: .vid/round/read made in this call (not older than
# .vid/round/read.prev, which the connect copies first), its round part read; else the read is whole
rscope_ok() { [ -n "${VID_READ_TICKETS:-}" ] && [ -s .vid/round/read ] || return 1; [ -z "$(find .vid/round/read.prev -newer .vid/round/read 2>/dev/null)" ] || return 1
  ! grep -q '^unread	round	' .vid/round/read; }
# rscope: the scoped read. The tickets named, and any published one the call's read holds no line of, read afresh (batched when the
# read's form is settled same, else a view each; never the check); the open and merged pull-request lists afresh; each such ticket's
# issue line read again with it (an open one's fresh, a closed one's none, the kept one and an `unread issue <n>` line when its read failed); every other line kept
# from the call's read, in the order a whole read gives them (the issue lines in the order of the list's numbers)
rscope() { cp .vid/round/read "$W/kr"
  awk '$1 == "published" { p[$2] = 1 } $1 == "withdrawn" { delete p[$2] } END { for (n in p) print n }' .vid/tw/log 2>/dev/null | sort -n > "$W/pn"
  awk -F'\t' '$1 == "ticket" { print $2 } $1 == "unread" && $2 == "ticket" { print $3 }' "$W/kr" | sort -u > "$W/kh"
  printf '%s\n' "$VID_READ_TICKETS" | tr ' ,' '\n\n' | sed 's/^#//' | grep -E '^[0-9]+$' | sort -u > "$W/kn" || :
  awk 'FILENAME == ARGV[1] { N[$0] = 1; next } FILENAME == ARGV[2] { H[$0] = 1; next } ($0 in N) || !($0 in H)' "$W/kn" "$W/kh" "$W/pn" > "$W/tt"
  awk 'FILENAME == ARGV[1] { T[$0] = 1; next } !($0 in T)' "$W/tt" "$W/pn" > "$W/pk"; sort -un "$W/tt" "$W/kn" > "$W/ti"   # ti: and a named one no longer published (withdrawn), its issue line read again too
  dsplit "$W/kr"   # the call's read in its parts
  prog now "reading $(grep -c . "$W/tt") tickets"; RRF=''; ( plists scoped ) > "$W/p1" 2> "$W/e" || { un round - > "$W/p1"; RRF=1; }
  awk -F'\t' 'FILENAME == ARGV[1] { T[$0] = 1; next } $1 == "issue" && !($2 in T)' "$W/ti" "$W/kp" > "$W/kpi"
  _sf=old; [ "$RFM" != new ] || _sf=new; if [ "$_sf" = new ]; then tkn "$W/ti" "$W/kpi" "$W/tk" 1; else tko "$W/ti" "$W/kpi" "$W/tk" 1; fi; bfs "$W/tt" "$W/pk" "$W/sb" "$_sf"
  if [ -n "$RRF" ]; then cat "$W/p1"; else grep -E '^(open|merged)	' "$W/p1" || :
    _up=$(awk -F'\t' '$1 == "issue" { n[++k] = $2 } END { print (k >= 2 && n[1] + 0 < n[k] + 0) ? "" : "r" }' "$W/kp")
    { cat "$W/kpi"; grep '^issue	' "$W/til" || :
      awk -F'\t' 'FILENAME == ARGV[1] { U[$3] = 1; next } $1 == "issue" && ($2 in U)' "$W/til" "$W/kp"; } | sort -t "$(printf '\t')" -k2,2n$_up
    { awk -F'\t' 'FILENAME == ARGV[1] { T[$0] = 1; next } $1 == "unread" && $2 == "issue" && !($3 in T)' "$W/ti" "$W/kp"; grep '^unread	issue	' "$W/til"; } || :   # an open ticket whose issue line could not be read again: its kept line, and this one saying so (kept too while not read again)
    grep -E '^(publish|main|result)	' "$W/kp" || :; fi
  # the tickets' part, in the log's order: a ticket read again its fresh lines, every other its kept ones
  awk -F'\t' -v P="$W/pn" -v T="$W/tt" -v K="$W/kt" 'BEGIN { while ((getline l < T) > 0) t[l] = 1 } { n = ($1 == "unread" ? $3 : $2); F[n] = F[n] $0 "\n" }
    END { while ((getline l < K) > 0) { split(l, x, "\t"); n = (x[1] == "unread" ? x[3] : x[2]); G[n] = G[n] l "\n" } while ((getline n < P) > 0) printf "%s", (n in t ? F[n] : G[n]) }' "$W/tk"
  smerge "$W/pk" "$W/sb"   # the sub-issues
  cat "$W/ka"; prog now "$(grep -c . "$W/tt") tickets read"; }
# dsplit <read>: a read's lines in its parts, $W/k<part>: the round read's (p), the tickets' (t), the sub-issues' (s), the rest (a)
dsplit() { for _r in p t s a; do : > "$W/k$_r"; done
  awk -F'\t' -v D="$W/k" '{ k = $1; if (r == "") r = "p"; if (r == "p" && !(k ~ /^(open|merged|issue|publish|main|result)$/ || (k == "unread" && $2 ~ /^(round|issue)$/))) r = "t"
      if (r == "t" && (k == "sub" || (k == "unread" && $2 == "sub"))) r = "s"; if ((r == "t" || r == "s") && (k ~ /^(assigned|abody|review)$/ || (k == "unread" && $2 ~ /^(assigned|abody|review)$/))) r = "a"
      print > (D r) }' "$1"; }
# smerge <tickets kept> <the sub-issue lines read>: the sub-issues' part, the kept trees' lines ($W/ks, those of the tickets kept) and the
# fresh, breadth first from the tickets in the log's order ($W/pn), each node once, as one whole read gives them
smerge() { awk -F'\t' -v K="$1" -v KS="$W/ks" 'BEGIN { while ((getline l < K) > 0) R[l] = 1
      while ((getline l < KS) > 0) { split(l, x, "\t"); if (x[1] == "sub" && (x[2] in R)) { KC[x[4]] = 1; print l } } close(KS)
      while ((getline l < KS) > 0) { split(l, x, "\t"); if (x[1] == "unread" && ((x[3] in R) || (x[3] in KC))) print l } }' > "$W/sk"
  cat "$2" "$W/sk" | awk -F'\t' -v A="$W/pn" '{ nd = $3; if (nd in B) B[nd] = B[nd] "\n" $0; else B[nd] = $0; if ($1 == "sub") CH[$3] = CH[$3] (CH[$3] == "" ? "" : " ") $4 }
    END { while ((getline l < A) > 0) Q[++q] = l; h = 1; while (h <= q) { p = Q[h++]; if (p in S) continue; S[p] = 1; if (p in B) print B[p]; m = split(CH[p], c, " "); for (i = 1; i <= m; i++) Q[++q] = c[i] } }'; }
# READ-DELTA: the read of what changed since the read before. KD keeps that read: its lines as it printed them (`read`), `meta` (`key
# <the read's form, kind, repository, login, prefix>`, `whole <epoch>` the start of the last whole read, `anchor <UTC>` GitHub's newest
# update when the read before began, `counts <open issues> <open watch issues> <issues> <open pull requests> <newest issue>` then, `merged
# <the records' merges' sum>`), `heads` (`<p> TAB <head branch>` an open pull request) and `tc` (the closed tickets whose comments it
# read); written whole (putd) by each read that read in the batched form, never by a scoped one, and in .vid/round/ alone, never saved.
# dread asks GitHub what changed since the anchor less DOVER (10 minutes, more than GitHub's clocks and its lists' lag apart), reads those
# items alone and takes every other line from the read before, each as a whole read makes it, in the same order. It reads whole instead
# when it cannot know: no read before, or one of another form, kind, repository, login or prefix, or one with a part unread; GitHub's
# counts of open issues, issues or open pull requests not those the read before and the changes give (an item deleted or moved away); a
# list at its limit; a list's order not known yet; any call failing; and, the safety net, once the last whole read is DWHOLE old: 6 hours,
# so a change GitHub dates no update for is seen within half a working day, while an active round reads whole about once in 30 reads.
# A pull request whose head moved (git ls-remote, the read's own) is read again whatever its update says. A ticket closed and accepted
# (.vid/decide/merges, merged-tickets) that the read before holds closed is never read again, by either read: its lines, its sub-issues
# among them, are the read before's
KD=.vid/round/kept; DFORM=d2; DOVER=600; DWHOLE=${VID_READ_WHOLE_EVERY:-21600}; DKF=''
jstr() { printf '"%s"' "$(printf '%s' "$1" | sed 's/[\\"]/\\&/g')"; }
isoof() { date -u -r "$1" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$1" '+%Y-%m-%dT%H:%M:%SZ'; }
dkey() { _dkk=p; [ -z "$BOD" ] || _dkk=b; printf '%s %s %s %s %s %s\n' "$DFORM" "$RFORM" "$_dkk" "$REPO" "$(lc "$ME")" "${PFX:--}"; }
dmk() { { cat .vid/decide/merged-prs .vid/decide/unit-merges 2>/dev/null || :; } | cksum | tr ' \t' '--'; }
# dk <out>: GitHub's counts and newest update, one query, before anything else is read: `<open issues> <open watch issues> <issues> <open
# pull requests> <newest issue> <newest update>` (tab-separated); DKF the file once it holds them
DKQ='.data.repository | [.k0.totalCount, .k1.totalCount, .k2.totalCount, .k3.totalCount, (.k4.nodes[0].number // 0), ([.k6.nodes[0].updatedAt, .k7.nodes[0].updatedAt] | map(select(. != null)) | max // "")] | @tsv'
dk() { printf "query { repository(owner: \"%s\", name: \"%s\") { k0: issues(states: OPEN) { totalCount } k1: issues(states: OPEN, labels: [%s]) { totalCount } k2: issues { totalCount } k3: pullRequests(states: OPEN) { totalCount } k4: issues(last: 1) { nodes { number } } k6: issues(first: 1, orderBy: {field: UPDATED_AT, direction: DESC}) { nodes { updatedAt } } k7: pullRequests(first: 1, orderBy: {field: UPDATED_AT, direction: DESC}) { nodes { updatedAt } } } }\n" "${REPO%%/*}" "${REPO#*/}" "$(jstr "${PFX}watch")" > "$W/dk.q"
  _dr=0; GQREAD=yes; ghc api graphql -F query=@"$W/dk.q" --jq "$DKQ" > "$1" 2> "$W/dk.e" || _dr=$?; GQREAD=''
  [ "$_dr" = 0 ] && grep -qE '^[0-9]+	[0-9]+	[0-9]+	[0-9]+	[0-9]+	[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z' "$1" && DKF=$1; }
# dok: the read before is there and of this form (meta's key), its parts in $W/k<part> (dsplit)
dok() { [ -s "$KD/meta" ] && [ -f "$KD/read" ] && [ "$(sed -n 's/^key //p' "$KD/meta")" = "$(dkey)" ] && dsplit "$KD/read"; }
# dack: in a whole read with the tickets, the tickets the read before holds closed and that are accepted since, but one the open issues
# list again ($W/p1, reopened): $W/pk them, $W/pr the rest of $W/pn; none, false
dack() { dok || return 1; awk -F'\t' -v P="$W/pn" -v KT="$W/kt" -v MG=.vid/decide/merges -v MT=.vid/decide/merged-tickets -v PK="$W/pk" -v RL="$W/p1" 'BEGIN {
      while ((getline l < MG) > 0) { split(l, x, "\t"); if (x[4] != "") AC[x[2]] = 1 } while ((getline l < MT) > 0) { split(l, x, "\t"); AC[x[1]] = 1 }
      while ((getline l < KT) > 0) { split(l, x, "\t"); if (x[1] == "ticket" && x[3] == "CLOSED") KC[x[2]] = 1 }
      while ((getline l < RL) > 0) { split(l, x, "\t"); if (x[1] == "issue") delete KC[x[2]] }
      printf "" > PK; while ((getline n < P) > 0) if ((n in AC) && (n in KC)) { print n > PK; k++ } else print n; exit !k }' > "$W/pr"; }
# dacc: the tickets the read before holds closed (its tickets' part, $W/kt) and that are accepted, but one GitHub lists open again and
# with no watch label ($W/ch), as a whole read's open issues show it (dack), one a line
dacc() { awk -F'\t' -v KT="$W/kt" -v MG=.vid/decide/merges -v MT=.vid/decide/merged-tickets 'BEGIN { while ((getline l < MG) > 0) { split(l, x, "\t"); if (x[4] != "") AC[x[2]] = 1 }
      while ((getline l < MT) > 0) { split(l, x, "\t"); AC[x[1]] = 1 } while ((getline l < KT) > 0) { split(l, x, "\t"); if (x[1] == "ticket" && x[3] == "CLOSED" && (x[2] in AC)) K[x[2]] = 1 } }
    $3 == "open" && $4 != "true" { delete K[$1] } END { for (n in K) print n }' "$W/ch"; }
# dtick <tickets read> <their lines> <the round read's lines>: the tickets' part in the log's order ($W/pn), a ticket read its lines read,
# any other its lines in the read before ($W/kt), but for a closed one's issue line once ncl would not read it (accepted, or in the list)
dtick() { awk -F'\t' -v P="$W/pn" -v T="$1" -v K="$W/kt" -v MG=.vid/decide/merges -v RL="$3" 'BEGIN { while ((getline l < T) > 0) t[l] = 1
      while ((getline l < MG) > 0) { split(l, x, "\t"); if (x[4] != "") A[x[2]] = 1 } while ((getline l < RL) > 0) { split(l, x, "\t"); if (x[1] == "issue") A[x[2]] = 1 } }
    { n = ($1 == "unread" ? $3 : $2); F[n] = F[n] $0 "\n" }
    END { while ((getline l < K) > 0) { split(l, x, "\t"); n = (x[1] == "unread" ? x[3] : x[2]); if ((n in A) && (x[1] == "issue" || (x[1] == "unread" && x[2] == "closed"))) continue; G[n] = G[n] l "\n" }
      while ((getline n < P) > 0) printf "%s", (n in t ? F[n] : G[n]) }' "$2"; }
# dsave <the read's lines> <the start of the last whole read> <heads> <tc>: the read kept, with DKF's counts and update
dsave() { [ -n "$DKF" ] || return 0; rm -rf "$W/kd"; mkdir "$W/kd" && cp "$1" "$W/kd/read" && cp "$3" "$W/kd/heads" && cp "$4" "$W/kd/tc" && awk -F'\t' -v A="$(cut -f6 "$DKF")" '$2 < A' "$5" > "$W/kd/seen" && { [ ! -f "$W/pn" ] || cp "$W/pn" "$W/kd/pn"; } &&
  awk -F'\t' -v K="$(dkey)" -v WH="$2" -v MK="$(dmk)" '{ printf "key %s\nwhole %s\nanchor %s\ncounts %s %s %s %s %s\nmerged %s\n", K, WH, $6, $1, $2, $3, $4, $5, MK; exit }' "$DKF" > "$W/kd/meta" &&
  mkdir -p .vid/round && putd "$KD" "$W/kd" || echo "ViD github: the read could not be kept for the next one, which reads whole" >&2; }
# dsort <kind>: its lines on stdin, in the order of the lists' numbers (DIR: n, or rn newest first, as the read before shows it)
dsort() { sort -t "$(printf '\t')" -k2,2$DIR -s; }
# dread: the read of what changed, whole in $W/dout and kept; false, nothing printed, when the read must be whole (above)
dchq() { printf '%s' '.[] | [.number, (if .pull_request then "p" else "i" end), .state, (([.labels[].name] | index('"$(jstr "${PFX}watch")"')) != null), .updated_at] | @tsv'; }
dread() { [ "$RFM" = new ] && dok || return 1; _wa=$(sed -n 's/^whole //p' "$KD/meta"); case $_wa in ''|*[!0-9]*) return 1 ;; esac
  [ $(($(date +%s) - _wa)) -lt "$DWHOLE" ] || return 1; _ae=$(epoch "$(sed -n 's/^anchor //p' "$KD/meta")"); [ "$_ae" -gt 0 ] || return 1
  ! grep -qE '^unread	(round|issue|assigned|abody)	' "$KD/read" || return 1
  dk "$W/dk1" || return 1; _se=$(isoof $((_ae - DOVER))) || return 1
  _dr=0; DELTAREAD=yes; ghc api "repos/$REPO/issues?state=all&sort=updated&direction=desc&since=$_se&per_page=100" --paginate --jq "$(dchq)" > "$W/ch0" 2> "$W/e" || _dr=$?; DELTAREAD=''; [ "$_dr" = 0 ] || return 1
  tr -d '\r' < "$W/ch0" | awk -F'\t' 'NF >= 5 && !s[$1]++' > "$W/ch"; [ "$(grep -c . "$W/ch")" -le 500 ] || return 1
  # GitHub's counts against the read before's lists and the changes: an item gone (deleted, moved away) reads whole; so do the lists' limits
  awk -F'\t' -v M="$KD/meta" -v K="$W/dk1" 'BEGIN { while ((getline l < M) > 0) if (l ~ /^counts /) { split(l, c, " "); AIP = c[4]; MIP = c[6] } getline l < K; split(l, k, "\t") }
    FILENAME == ARGV[1] { if ($1 == "issue") I[$2] = 1; else if ($1 == "open") P[$2] = 1; next }
    $2 == "i" { if ($3 == "open" && $4 != "true") I[$1] = 1; else delete I[$1]; if ($1 + 0 > MIP + 0) NI++; next } { if ($3 == "open") P[$1] = 1; else delete P[$1] }
    END { for (x in I) ni++; for (x in P) np++; exit !(ni + 0 == k[1] - k[2] && np + 0 == k[4] && k[3] + 0 == AIP + NI && ni < 1000 && np < 200) }' "$W/kp" "$W/ch" || return 1
  # each item the read before read at the update GitHub lists now (kept `seen`, only updates older than that read's anchor, so a change
  # in the same second as one it saw is never taken for it) left out: no change since
  awk -F'\t' 'FILENAME == ARGV[1] { U[$1] = $2; next } !(($1 in U) && U[$1] == $5)' "$KD/seen" "$W/ch" > "$W/chf" 2> /dev/null || cp "$W/ch" "$W/chf"
  cut -f1,5 "$W/ch" > "$W/dseen"
  # main and the reports, as a whole read takes them; with them each open pull request's head, one moved read again
  rm -f "$W/lsr"; ( ptail ) > "$W/pt"; _lo=''; [ -s .vid/round/code-url ] && [ -s "$W/lsr" ] && _lo=1
  awk -F'\t' -v H="$KD/heads" -v L="$W/lsr" -v OK="$_lo" 'BEGIN { while ((getline l < H) > 0) { split(l, x, "\t"); B[x[1]] = x[2] } if (OK) while ((getline l < L) > 0) { split(l, x, "\t"); R[x[2]] = x[1] } }
    FILENAME == ARGV[1] { C[$1] = 1; next } $1 == "open" && !($2 in C) { r = "refs/pull/" $2 "/head"; h = ""; if (r in R) h = R[r]; else if (($2 in B) && (("refs/heads/" B[$2]) in R)) h = R["refs/heads/" B[$2]]; if (h != $4) print $2 }' "$W/chf" "$W/kp" > "$W/dsus"
  # the issues read again: each changed one but, closed, one GitHub auto's lines hold only while open, and in GitHub manual a ticket the read
  # before holds closed and accepted since (dacc)
  awk -F'\t' '$2 == "i" { print $1 }' "$W/chf" > "$W/dcx"; dacc > "$W/dac"; awk -F'\t' -v B="$BOD" 'FILENAME == ARGV[1] { A[$1] = 1; next } $2 == "i" && ($3 == "open" || (B != "" && !($1 in A))) { print $1 }' "$W/dac" "$W/chf" > "$W/dci"; { awk -F'\t' '$2 == "p" { print $1 }' "$W/chf"; cat "$W/dsus"; } | sort -un > "$W/dcp"
  : > "$W/di"; : > "$W/dq"; GQF=''; gq i "$W/dci" "$W/di"; [ -z "$GQF" ] && [ ! -s "$W/gqx" ] || return 1; gq q "$W/dcp" "$W/dq"; [ -z "$GQF" ] && [ ! -s "$W/gqx" ] || return 1
  [ "$(grep -c '^M	' "$W/di")" = "$(grep -c . "$W/dci")" ] && [ "$(grep -c '^N	' "$W/dq")" = "$(grep -c . "$W/dcp")" ] || return 1
  # the round read's lines: the open, the merged and the open issues', each list's kept lines but the changed items' and theirs read again
  # the lists' order: GitHub's, by creation, here by number, the read before's in one direction and no issue new to the repository that
  # was made before the read before (one moved in from another), else whole
  DIR=$(awk -F'\t' '$1 == "open" || $1 == "issue" || $1 == "assigned" { if (!($1 in F)) F[$1] = $2; else if (D == "" && !($1 in S)) { S[$1] = 1; D = (F[$1] + 0 < $2 + 0 ? "n" : "rn") } } END { print D }' "$W/kp" "$W/ka")
  awk -F'\t' -v D="$DIR" '$1 == "open" || $1 == "issue" || $1 == "assigned" { if (($1 in L) && ((D == "n" && $2 + 0 <= L[$1] + 0) || (D == "rn" && $2 + 0 >= L[$1] + 0))) bad = 1; L[$1] = $2 } END { exit bad }' "$W/kp" "$W/ka" || return 1
  awk -F'\t' -v M="$KD/meta" -v A="$(isoof $((_ae - DOVER)))" 'BEGIN { while ((getline l < M) > 0) if (l ~ /^counts /) { split(l, c, " "); MI = c[6] } } $1 == "M" && $2 + 0 > MI + 0 && $7 < A { bad = 1 } END { exit bad }' "$W/di" || return 1
  sed -n 's/^O	//p' "$W/dq" > "$W/fo"; allc "$W/fo" 7 8 2> /dev/null || return 1
  { awk -F'\t' 'FILENAME == ARGV[1] { C[$1] = 1; next } $1 == "open" && !($2 in C)' "$W/dcp" "$W/kp"; pfo < "$W/fo"; } | dsort > "$W/dol"
  _rm=''; [ "$(sed -n 's/^merged //p' "$KD/meta")" = "$(dmk)" ] || _rm=1
  awk -F'\t' 'FILENAME == ARGV[1] { if ($1 == "N" && $3 == "MERGED") f = 1; C[$2] = 1; next } $1 == "merged" && ($2 in C) { f = 1 } END { exit !f }' "$W/dq" "$W/kp" && _rm=1
  if [ -n "$_rm" ]; then ( pmerged ) > /dev/null 2>&1 && allc "$W/m" 5 0 2> /dev/null || return 1; pfm < "$W/m" > "$W/dml"; else grep '^merged	' "$W/kp" > "$W/dml" || :; fi
  awk -F'\t' '$1 == "M" && $3 == "OPEN" && $6 == 0 { O[$2] = 1 } $1 == "R" && ($2 in O) { print substr($0, 3) }' "$W/di" > "$W/fi"; allc "$W/fi" 3 0 2> /dev/null || return 1
  { awk -F'\t' 'FILENAME == ARGV[1] { C[$1] = 1; next } $1 == "issue" && !($2 in C)' "$W/dcx" "$W/kp"; sed 's/^/issue	/' "$W/fi"; } | dsort > "$W/dil"
  [ -n "$DIR" ] || { [ "$(grep -c . "$W/dol")" -le 1 ] && [ "$(grep -c . "$W/dil")" -le 1 ]; } || return 1
  cat "$W/dol" "$W/dml" "$W/dil" > "$W/p1"
  # the publish lines: each pull request pubprs names, read again when it changed or the read before has none of it
  awk -F'\t' -v OFS='\t' '$1 == "open" { print $2, "", "", "", "", "", "", "", "", $11 }' "$W/dol" > "$W/o"; pubprs > "$W/pp"
  awk -F'\t' 'FILENAME == ARGV[1] { C[$1] = 1; next } FILENAME == ARGV[2] { if ($1 == "publish") { K[$2] = 1; if ($3 == "unread") C[$2] = 1 } next } ($1 in C) || !($1 in K)' "$W/dcp" "$W/kp" "$W/pp" > "$W/ppf"
  : > "$W/pq"; : > "$W/gqf"; [ ! -s "$W/ppf" ] || gqall p "$W/ppf" "$W/pq"
  awk -F'\t' 'FILENAME == ARGV[1] { F[$1] = 1; next } $1 == "publish" && !($2 in F)' "$W/ppf" "$W/kp" > "$W/dvk"; : > "$W/dv"
  for n in $(cat "$W/pp"); do if grep -qx "$n" "$W/ppf"; then _pf=$(awk -F'\t' -v n="$n" '$2 == n { print $3; exit }' "$W/gqf")
      if [ -n "$_pf" ]; then printf 'publish\t%s\tunread\t%s\n' "$n" "$_pf"; else awk -F'\t' -v OFS='\t' -v n="$n" '$2 == n && $1 != "P" { $2 = ""; sub(/\t\t/, "\t"); print }' "$W/pq" | pubrev "$n"; fi
    else awk -F'\t' -v n="$n" '$2 == n' "$W/dvk"; fi; done >> "$W/dv"
  awk -F'\t' -v OFS='\t' 'FILENAME == ARGV[1] { if ($1 == "N") B[$2] = $4; next } FILENAME == ARGV[2] { if (!($1 in B)) B[$1] = $2; next } $1 == "open" { print $2, B[$2] }' "$W/dq" "$KD/heads" "$W/dol" > "$W/dh"
  if [ -z "$BOD" ]; then cat "$W/p1" "$W/dv" "$W/pt" > "$W/dout"; dsave "$W/dout" "$_wa" "$W/dh" "$KD/tc" "$W/dseen"; return 0; fi
  # the tickets: each changed, new, unread, needing its comments or in a tree that changed, read again; a closed and accepted one never
  awk '$1 == "published" { p[$2] = 1 } $1 == "withdrawn" { delete p[$2] } END { for (n in p) print n }' .vid/tw/log 2>/dev/null | sort -n > "$W/pn"
  # the tickets: one withdrawn since, or one published since that the read before holds in a ticket's tree, changes the trees: whole
  [ -f "$KD/pn" ] && awk -F'\t' -v P="$W/pn" -v KS="$W/ks" 'BEGIN { while ((getline n < P) > 0) N[n] = 1; while ((getline l < KS) > 0) { split(l, x, "\t"); if (x[1] == "sub") C[x[4]] = 1 } }
    { K[$1] = 1; if (!($1 in N)) bad = 1 } END { for (n in N) if (!(n in K) && (n in C)) bad = 1; exit bad }' "$KD/pn" || return 1
  awk -F'\t' -v P="$W/pn" -v KT="$W/kt" -v KS="$W/ks" -v DI="$W/di" -v MG=.vid/decide/merges -v DA="$W/dac" -v TC="$KD/tc" -v RL="$W/p1" -v PK="$W/pk" 'BEGIN {
      while ((getline n < P) > 0) PN[n] = 1; close(P)
      while ((getline l < MG) > 0) { split(l, x, "\t"); if (x[4] != "") MA[x[2]] = 1 } while ((getline l < DA) > 0) AC[l] = 1
      while ((getline l < RL) > 0) { split(l, x, "\t"); if (x[1] == "issue") OI[x[2]] = 1 } while ((getline l < TC) > 0) TR[l] = 1
      while ((getline l < KT) > 0) { split(l, x, "\t"); if (x[1] == "ticket") { KH[x[2]] = 1; ST[x[2]] = x[3] } else if (x[1] == "unread") U[x[3]] = 1 }
      while ((getline l < KS) > 0) { split(l, x, "\t"); if (x[1] == "sub") SR[x[4]] = x[2]; else if (x[1] == "unread") US[x[3]] = 1 }
      for (n in US) { r = (n in PN) ? n : SR[n]; if (r != "") U[r] = 1 }
      while ((getline l < DI) > 0) { split(l, x, "\t"); if (x[1] != "M") continue; c = x[2]; p = x[4]; U[c] = 1; if (c in SR) U[SR[c]] = 1; if (p in SR) U[SR[p]] = 1; if (p in PN) U[p] = 1 }
      printf "" > PK; while ((getline n < P) > 0) { if (n in AC) { print n > PK; continue }
        if ((n in U) || !(n in KH) || (ST[n] == "CLOSED" && !(n in MA) && !(n in OI) && !(n in TR))) print n; else print n > PK } }' > "$W/tt" || return 1
  prog now "reading $(grep -c . "$W/tt") tickets"
  tkn "$W/tt" "$W/p1" "$W/tk"; bfs "$W/tt" "$W/pk" "$W/sb" new; dtick "$W/tt" "$W/tk" "$W/p1" > "$W/dtk"; smerge "$W/pk" "$W/sb" > "$W/dsb"
  # the assigned issues: the kept but the changed, and each changed one open, the owner's and no watch issue, read again
  awk -F'\t' -v me="$(lc "$ME")" '$1 == "M" && $3 == "OPEN" && $6 == 0 && index("," tolower($5) ",", "," me ",") > 0 { O[$2] = 1 }
    $1 == "Q" { s = substr($0, 3); if (s ~ /^\002/) { split(s, x, "\t"); if (x[2] in O) print s > B } else { split(s, x, "\t"); if (x[1] in O) print s } }' B="$W/fab0" "$W/di" > "$W/fa1"; [ -f "$W/fab0" ] || : > "$W/fab0"
  allc "$W/fa1" 3 0 2> /dev/null || return 1
  { awk -F'\t' -v OFS='\t' 'FILENAME == ARGV[1] { C[$1] = 1; next } ($1 == "assigned" || $1 == "abody") && !($2 in C) { print $2, ++k, $0 }' "$W/dcx" "$W/ka"
    awk -F'\t' -v OFS='\t' -v B="$W/fab0" 'BEGIN { while ((getline l < B) > 0) { split(l, x, "\t"); n = x[2]; L[n, ++c[n]] = substr(l, length(x[1] x[2]) + 3) } }
      { n = $1; print n, 1000000 + (++k), "assigned", n, ($2 == "" ? "-" : $2), ($3 == "" ? "-" : $3), $4; m = c[n] + 0; while (m > 0 && L[n, m] == "") m--; for (i = 1; i <= m; i++) print n, 1000000 + (++k), "abody", n, L[n, i] }' "$W/fa1"; } |
    sort -t "$(printf '\t')" -k1,1$DIR -k2,2n | cut -f3- > "$W/das"
  [ "$(grep -c '^assigned	' "$W/das")" -lt "${VID_ASSIGNED_LIMIT:-1000}" ] && { [ -n "$DIR" ] || [ "$(grep -c '^assigned	' "$W/das")" -le 1 ]; } || return 1
  rvread > "$W/drv"   # a review asked of a team the owner joined dates no pull request: read each time
  cat "$W/p1" "$W/dv" "$W/pt" "$W/dtk" "$W/dsb" "$W/das" "$W/drv" > "$W/dout"; prog now "$(grep -c . "$W/pn") tickets read"
  awk 'FILENAME == ARGV[1] { T[$0] = 1; next } FILENAME == ARGV[2] { if (!($0 in T)) K[$0] = 1; next } ($0 in K)' "$W/tt" "$KD/tc" "$W/pn" | cat - "$W/ncn" | sort -un > "$W/dtc"
  dsave "$W/dout" "$_wa" "$W/dh" "$W/dtc" "$W/dseen"; return 0; }
# FP-P1 F-44: rvread, the code repository's open pull requests asking the owner's review (a team's request among them), the owner's newest
# state from latestReviews; a read that fails, or one at its limit, says `unread review`, so no item closes on it
VQ='.[] | [.number, .title, (.author.login // "-"), ([.latestReviews[] | (.author.login // "-") + ":" + .state] | join(","))] | @tsv'
rvread() { VL=${VID_REVIEW_LIMIT:-100}; VM=$(printf '%s' "$ME" | tr 'A-Z' 'a-z')
  if ghc pr list -R "$REPO" --state open --search 'review-requested:@me' --limit "$VL" --json number,title,author,latestReviews --jq "$VQ" > "$W/rv" 2> "$W/e"; then
    [ "$(grep -c . "$W/rv")" -lt "$VL" ] || printf 'unread\treview\t-\t%s or more open pull requests ask your review: the list may be cut\n' "$VL"
    tr -d '\r' < "$W/rv" | awk -F'\t' -v OFS='\t' -v me="$VM" 'NF { s = "-"; n = split($4, r, ","); for (i = 1; i <= n; i++) { j = index(r[i], ":"); if (j && tolower(substr(r[i], 1, j - 1)) == me) s = substr(r[i], j + 1) } print "review", $1, ($3 == "" ? "-" : $3), s, $2 }'
  else un review -; fi; }
# spcall <gh arguments…> (SPEC-ON-GITHUB part 2, R1): with SPC=<owner/name> set, the one list a call is held to, for that repository alone, named in
# each call: repo view <it>; pr create, and pr edit|view|comment|close <n>, and issue comment|close <n>, each with one -R <it> and the options
# below, a number and never an address (an address names a repository of its own); api graphql -F query=@<file> [--jq <q>], one query with that
# repository's own fields and nothing past them (spq); api -X POST repos/<it>/pulls/<n>/comments/<id>/replies --input <file> [--jq <q>]; under
# PROBEREAD the change probe's GET of its newest updated item; on the spec's home alone (HM), for a request (THREE-LAYERS-3, ask-put), issue create, and
# issue edit|reopen <n>. And gh auth status, which names no repository: the check a failed call has made (signnow)
spcall() { _sl=$(lc "$SPC"); sn() { case ${1:-} in ''|*[!0-9]*) return 1 ;; esac; }; printf '%s\n' "$SPC" | LC_ALL=C grep -qxE '[A-Za-z0-9-]+/[A-Za-z0-9._-]+' || gref "'$SPC' is not <owner>/<name>"
  _so=''; _sp=''; case "$1 ${2:-}" in 'issue create'|'issue edit'|'issue reopen') [ -n "${HM:-}" ] && [ "$(lc "$HM")" = "$_sl" ] || gref "gh $1 $2 is allowed on the spec's home alone, for a request, not on $SPC" ;; esac
  case "$1 ${2:-}" in 'auth status') [ $# -eq 2 ] || gref 'gh auth status takes nothing more'; return 0 ;;
    'repo view') _so=' --json --jq ' ;; 'pr create') _so=' --head --base --title --body-file ' ;; 'pr edit'|'issue create'|'issue edit') _so=' --title --body-file ' ;; 'pr view') _so=' --json --jq ' ;;
    'pr comment'|'issue comment') _so=' --body-file ' ;; 'pr close'|'issue close'|'issue reopen') ;;
    "api repos/$SPC/issues?${PROBEQ:-}") [ "${PROBEREAD:-}" = yes ] && [ $# -eq 4 ] && [ "$3" = --jq ] || gref "gh api on $SPC's issues list is the change probe's GET alone"; return 0 ;;
    'api graphql') { [ $# -eq 4 ] || { [ $# -eq 6 ] && [ "$5" = --jq ]; }; } && [ "$3" = -F ] && case $4 in query=@?*) true ;; *) false ;; esac && spq "${4#query=@}" "$_sl" || gref "gh api graphql is allowed as one query file of $SPC, a read of that repository alone"
      return 0 ;;
    'api -X') { [ $# -eq 6 ] || { [ $# -eq 8 ] && [ "$7" = --jq ]; }; } && [ "$3" = POST ] && [ "$5" = --input ] && [ -f "$6" ] || gref "gh api is allowed on $SPC as a query, or as the reply to a comment on a line (-X POST … --input <file>)"
      _sp=$(lc "$4"); case $_sp in "repos/$_sl/pulls/"*/comments/*/replies) _sp=${_sp#"repos/$_sl/pulls/"}; _sp=${_sp%/replies}; sn "${_sp%%/*}" && sn "${_sp##*/}" && [ "$_sp" = "${_sp%%/*}/comments/${_sp##*/}" ] ;; *) false ;; esac || gref "gh api -X POST is allowed on $SPC for the reply to a comment on a line alone, not '$4'"
      return 0 ;;
    *) gref "gh $1 ${2:-} is not allowed on $SPC" ;; esac
  _sc="$1 $2"; _sr=0; _s=''; _sk=0; for _a in "$@"; do _sk=$((_sk + 1)); [ $_sk -gt 2 ] || continue
    if [ -n "$_s" ]; then [ "$_s" != R ] || { [ "$(lc "$_a")" = "$_sl" ] && _sr=$((_sr + 1)); } || gref "gh $_sc names $_a, and only $SPC may be reached"; [ "$_s" != --head ] || case $_a in *:*) gref "gh $_sc takes a branch of $SPC, not '$_a'" ;; esac; _s=''; continue; fi
    case $_a in -R|--repo) [ "$_sc" != 'repo view' ] || gref 'gh repo view takes the repository as its one word'; _s=R ;;
      -*) case "$_so" in *" $_a "*) _s=$_a ;; *) gref "gh $_sc on $SPC does not take $_a" ;; esac ;;
      *) [ -z "$_sp" ] || gref "gh $_sc on $SPC takes one item"; _sp=$_a ;; esac; done
  [ -z "$_s" ] || gref "gh $_sc: $_s has no value"
  case $_sc in 'repo view') [ "$(lc "$_sp")" = "$_sl" ] || gref "gh repo view names '$_sp', and only $SPC may be reached" ;;
    'pr create'|'issue create') [ -z "$_sp" ] && [ "$_sr" = 1 ] || gref "gh $_sc is allowed with -R $SPC alone" ;;
    *) sn "$_sp" && [ "$_sr" = 1 ] || gref "gh $_sc is allowed as a number and -R $SPC alone" ;; esac; }
# spq <file> <owner/name, lower case>: 0 when the file is one GraphQL query whose own fields are repository(owner: "…", name: "…"), that one by its name written
# out, and rateLimit, and which names no field that leads from it to another repository; a mutation, a variable, a fragment by name, a second query, a comment or an escape: 1
spq() { [ -f "$1" ] && ! grep -qi mutation "$1" && LC_ALL=C awk -v W="$2" 'function bad() { no = 1; exit }
    { t = t $0 " " }
    END { if (no) exit 1; n = 0
      while (t != "") { c = substr(t, 1, 1)
        if (c ~ /[ \t\r,]/) { t = substr(t, 2); continue }
        if (c == "\"") { t = substr(t, 2); i = index(t, "\""); if (i < 1) exit 1; s = substr(t, 1, i - 1); if (s ~ /\\/) exit 1; T[++n] = "\"" s; t = substr(t, i + 1); if (substr(t, 1, 1) == "\"") exit 1; continue }
        if (match(t, /^[A-Za-z_][A-Za-z0-9_]*/) || match(t, /^-?[0-9]+/) || match(t, /^\.\.\./) || match(t, /^[][{}():!]/)) { T[++n] = substr(t, 1, RLENGTH); t = substr(t, RLENGTH + 1); continue }
        exit 1 }
      i = 1; if (T[1] == "query") i = 2; if (T[i] != "{") exit 1
      for (; i <= n; i++) { x = T[i]
        if (x == "(") { p++; continue } if (x == ")") { p--; continue } if (p > 0) continue
        if (x == "{") { d++; continue } if (x == "}") { d--; if (d == 0 && i != n) exit 1; continue }
        if (x !~ /^[A-Za-z_]/) { if (d == 1 && x != ":") exit 1; continue }
        if (T[i + 1] == ":") continue
        if (d == 1) { if (x == "rateLimit") continue; if (x != "repository" || T[i + 1] != "(") exit 1; o = m = ""
          for (j = i + 2; T[j] != ")"; j += 3) { if (j > n || T[j + 1] != ":" || T[j + 2] !~ /^"/) exit 1; v = tolower(substr(T[j + 2], 2)); if (T[j] == "owner" && o == "") o = v; else if (T[j] == "name" && m == "") m = v; else exit 1 }
          if (o "/" m != W) exit 1; r++; continue }
        if (x ~ /^(repository|repositories|repositoriesContributedTo|topRepositories|starredRepositories|owner|parent|source|forks|headRepository|headRepositoryOwner|baseRepository|templateRepository|viewer|organization|organizations|enterprise)$/) exit 1 }
      exit !(d == 0 && p == 0 && r > 0) }' "$1"; }
# ghc: the one way to call gh — the allow-list, checked at every call
ghc() {
  [ -z "${W:-}" ] || { [ ! -f "$W/signout" ] || signref; [ ! -f "$W/authfail" ] || authref; }   # call-cost part 4: a sign-in lost mid-call (signchk) makes no more calls (this function, read alone by a case, finds W, VCF and AUTHK unset)
  if [ -n "${SPC:-}" ]; then spcall "$@"   # SPEC-ON-GITHUB part 2, R1: with a repository set, its own list alone
  elif hubcall "$@"; then hubok "$@"; else   # EC-6.3: a call naming the hub is the hub's allow-list's alone
  case "$1 ${2:-}" in
    # FP-P1 F-44: the read's pull requests asking the owner's review, of the code repository alone; every other pr list as below
    'pr list') case " $* " in *' review-requested:@me '*) [ -n "$REPO" ] && [ "${3:-}" = -R ] && [ "${4:-}" = "$REPO" ] || gref "gh pr list of the reviews asked of the owner is allowed on the code repository alone (FP-P1 F-44)" ;; esac ;;
    'auth status'|'repo view'|'label create'|'issue create'|'issue edit'|'issue view'|'issue list'|'issue comment'|'issue close'|'issue reopen'|'pr view'|'pr list'|'pr comment') ;;   # GM-4 K1 (E6): issue reopen, tw-reopen's alone
    'pr create') [ "${SPUB:-}" = yes ] || gref "gh pr create is allowed in spec-publish alone (GM-4 K13): the folder's pull request" ;;
    'pr close') [ "${SPUB:-}" = yes ] || gref "gh pr close is allowed in spec-publish alone (FB-1 B1): an older folder pull request, replaced" ;;
    'pr edit') [ "${SPUB:-}" = yes ] || gref "gh pr edit is allowed in spec-publish alone (FP-P1 F-42): a reused folder pull request given this publish's title and body" ;;
    'label list') [ "${RULEREAD:-}" = yes ] && [ $# -eq 10 ] && [ "$3" = -R ] && [ "$4" = "$REPO" ] && [ "$5" = --limit ] && [ "$7" = --json ] && [ "$8" = name ] && [ "$9" = --jq ] && [ "${10}" = '.[].name' ] || gref "gh label list is allowed in rules-read alone, as label list -R <the code repository> --limit <n> --json name --jq .[].name (BL2-3 §4)" ;;
    'repo create')   # 0.26.10.28.7 (R6): the share repository alone, private, in share-create; FB-2 A1: else the one repository mkrepo was given (MKREPO, set there alone), private
      if [ "${SHARE:-}" = yes ]; then [ "${SCREATE:-}" = yes ] && [ -n "${SREPO:-}" ] && [ "${3:-}" = "$SREPO" ] && [ "${4:-}" = --private ] && [ $# -eq 4 ] || gref "gh repo create is allowed for the share repository alone, --private, in share-create"
      else [ -n "${MKREPO:-}" ] && [ "${3:-}" = "$MKREPO" ] && [ "${4:-}" = --private ] && [ $# -eq 4 ] || gref "gh repo create is allowed for the repository the setup names alone (repo:, spec-repo:, state-repo: or spec-home:), --private, in code-setup, spec-setup, state-setup or home-setup"; fi ;;
    api\ *) _p=''; _s=''; _m=''; _fl=''; _fn=0; _fv=''; _in=''; for _a in "$@"; do if [ -n "$_s" ]; then [ "$_s" = X ] && _m=$_a; [ "$_s" = F ] && _fv=$_a; [ "$_s" = I ] && _in=$_a; _s=''; continue; fi; case "$_a" in -X) _s=X ;; -f) _s=1; _fl=1; _fn=$((_fn + 1)) ;; -F) _s=F; _fl=1; _fn=$((_fn + 1)) ;; --jq) _s=1 ;; --input) _s=I ;; --paginate) ;; api) ;; *) _p=$_a ;; esac; done
      # IR I1: record-read's reads, GETs alone of the linked repository RR, only inside record-read: --jq and --paginate are its only options
      if [ "${RECREAD:-}" = yes ]; then
        _p=''; _s=''; for _a in "$@"; do if [ -n "$_s" ]; then _s=''; continue; fi
          case "$_a" in api) ;; --jq) _s=q ;; --paginate) ;; -*) gref "gh api in record-read does not take $_a: it reads, and writes nothing" ;; *) [ -z "$_p" ] || gref 'gh api in record-read takes one path'; _p=$_a ;; esac; done
        [ -z "$_s" ] || gref 'gh api in record-read: an option with no value'
        case "$_p" in "repos/$RR/pulls/"[0-9]*) _q=${_p#repos/$RR/pulls/}; _q=${_q%/files}; case "$_q" in ''|*[!0-9]*) gref "not a pull request's read: '$_p'" ;; esac ;;
          "repos/$RR/contents/"?*) printf '%s\n' "$_p" | grep -qE '^[^?#]+[?]ref=[0-9a-f]{40}$' || gref "a file is read at a commit alone, its path with no ? and no #: '$_p'" ;;
          *) gref "gh api in record-read reads the linked pull request and its files alone, not '$_p'" ;; esac
      # SPEC-ON-GITHUB R6: hand-over's read of the account the spec is handed to, a GET of that one login, only inside hand-over
      elif [ "${USERREAD:-}" = yes ]; then [ $# -eq 4 ] && [ -n "${WHO:-}" ] && [ "$2" = "users/$WHO" ] && [ "$3" = --jq ] && [ "$4" = .type ] || gref 'gh api in hand-over reads the one account named, and writes nothing'
      # 0.26.10.28.7 (R6): the share's reads and its one write, each tied to SREPO, LOGIN or WHO, and only inside a share subcommand
      elif [ "${SHARE:-}" = yes ]; then
        # each argument one of the share's exact forms: --jq <q>, --paginate, -X PUT, -f permission=pull, and one path; anything else
        # (--method, an attached -X…, a field, --input) is refused, since a field makes gh api a POST
        _p=''; _m=''; _f=''; _g=''; _s=''; for _a in "$@"; do if [ -n "$_s" ]; then case "$_s" in X) [ "$_a" = PUT ] || gref "gh api in a share subcommand takes -X PUT alone"; _m=PUT ;; f) [ "$_a" = permission=pull ] || gref "gh api in a share subcommand takes -f permission=pull alone"; _f=yes ;; esac; _s=''; continue; fi
          case "$_a" in api) ;; -X) _s=X ;; -f) _s=f ;; --jq) _s=q ;; --paginate) _g=yes ;; -*) gref "gh api in a share subcommand does not take $_a" ;; *) [ -z "$_p" ] || gref 'gh api in a share subcommand takes one path'; _p=$_a ;; esac; done
        [ -z "$_s" ] || gref "gh api in a share subcommand: an option with no value"
        case "$_p" in repos/*/collaborators/*) [ -z "$_f" ] || [ "$_m" = PUT ] || gref "a field is taken only by the invitation" ;; *) [ -z "$_f" ] || gref "a field is taken only by the invitation" ;; esac
        case "$_p" in repos/*/invitations) ;; *) [ -z "$_g" ] || gref "--paginate is taken only by the invitations read" ;; esac
        case "$_p" in
        user) [ -z "$_m" ] || gref "gh api user is a read" ;;
        users/*) [ -z "$_m" ] && lform "${WHO:-}" && [ "$_p" = "users/$WHO" ] || gref "gh api users/<name> is allowed only as a read of the one account the user named to invite, in GitHub's login form, with nothing after it" ;;
        orgs/*) [ -z "$_m" ] && [ -n "${SOWN:-}" ] && [ -n "${LOGIN:-}" ] && [ "$_p" = "orgs/$SOWN/memberships/$LOGIN" ] || gref "gh api orgs/ is allowed only as a read of your membership of the share repository's owner" ;;
        repos/*/collaborators/*) [ -n "${SREPO:-}" ] && lform "${WHO:-}" && [ "$_p" = "repos/$SREPO/collaborators/$WHO" ] && { [ -z "$_m" ] || [ "$_m" = PUT ]; } || gref "gh api on a collaborator is allowed only on the share repository, for the one account named, as a read or -X PUT" ;;
        repos/*/invitations) [ -n "${SREPO:-}" ] && [ "$_p" = "repos/$SREPO/invitations" ] && [ -z "$_m" ] || gref "gh api on invitations is allowed only as a read of the share repository's" ;;
        *) gref "gh api in a share subcommand is allowed for the share's own calls only, not '$_p'" ;; esac
      else
      [ -z "$_in" ] || [ "${SPUB:-}" = yes ] || [ "${TPLAN:-}" = yes ] || gref "gh api --input is spec-publish's and team-plan's alone (GM-4 K13, FP-P1 F-45)"
      case "$_p" in graphql)   # FB-3 A2: one query of one repository, in results-fetch alone; A1.4: and closing-prs
          # CALL-COST §5.1: and round-read's batched read (GQREAD, gq's alone): -F query=@<a file>, its text a query of the code repository, no mutation
          if [ "${GQREAD:-}" = yes ]; then [ -z "$_m$_in" ] && [ "$_fn" = 1 ] && [ $# -eq 6 ] && [ "${3:-}" = -F ] && [ "${5:-}" = --jq ] && case "${4:-}" in query=@?*) _gf=${4#query=@}; [ -f "$_gf" ] && [ "$(head -c 6 "$_gf")" = 'query ' ] && ! grep -q mutation "$_gf" && grep -qF "{ repository(owner: \"${REPO%%/*}\", name: \"${REPO#*/}\") {" "$_gf" ;; *) false ;; esac || gref "gh api graphql in round-read is allowed as one query file of the code repository, a query and no mutation"
          # call-cost part 8 (§5.5): and tw-outside's batched search (OUTREAD, osr's alone): -F query=@<a file>, a query and no mutation, each
          # search of it on the code repository alone
          elif [ "${OUTREAD:-}" = yes ]; then [ -z "$_m$_in" ] && [ "$_fn" = 1 ] && [ $# -eq 6 ] && [ "${3:-}" = -F ] && [ "${5:-}" = --jq ] && case "${4:-}" in query=@?*) _gf=${4#query=@}; [ -f "$_gf" ] && [ "$(head -c 6 "$_gf")" = 'query ' ] && ! grep -q mutation "$_gf" && ! grep -q 'repository(' "$_gf" && [ "$(grep -o 'search(query: "[^ ]*' "$_gf" | sort -u)" = "search(query: \"repo:$REPO" ] ;; *) false ;; esac || gref "gh api graphql in tw-outside is allowed as one query file of searches of the code repository, a query and no mutation"
          else [ "${RESREAD:-}" = yes ] && [ -z "$_m$_fv$_in" ] && [ "$_fn" = 1 ] && [ "${3:-}" = -f ] && case "${4:-}" in 'query=query { repository(owner: '*) true ;; *) false ;; esac || gref "gh api graphql is allowed in results-fetch and closing-prs alone, as one query of one repository"; fi ;;
        "repos/$REPO/pulls/"[0-9]*"/files?per_page=100") _q=${_p#"repos/$REPO/pulls/"}; case "${_q%/files*}" in *[!0-9]*) gref "not a pull request's files: '$_p'" ;; esac   # FB-3 A1.4: pr-files' read
          [ "${PRREAD:-}" = yes ] && [ -z "$_fl" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on a pull request's files is allowed as pr-files' read alone (a GET, no field)" ;;
        "repos/$REPO/milestones"|"repos/$REPO/milestones/"[0-9]*) ;;
        "repos/$REPO/git/trees/"*) _q=${_p#"repos/$REPO/git/trees/"}; _q=${_q%"?recursive=1"}; case "$_q" in *[!0-9a-f]*|'') gref "not a tree's read: '$_p'" ;; esac   # FB-3 B1: the folder's names and ids
          { [ "${SPUB:-}" = yes ] || [ "${FOLDREAD:-}" = yes ] || [ "${RULEREAD:-}" = yes ]; } && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on a tree is allowed only in spec-publish, spec-folder and the team's rules read (BL2-3 §4), as a read alone (a GET, no field)" ;;
        "repos/$REPO/git/blobs"|"repos/$REPO/git/trees"|"repos/$REPO/git/commits"|"repos/$REPO/git/refs")   # GM-4 K13: spec-publish's git data calls alone
          # FP-P1 F-45 (§14 design 4): and team-plan's, under TPLAN: git/trees and git/commits, and git/refs whose body makes refs/heads/vid-plan alone
          if [ "${TPLAN:-}" = yes ]; then [ "$_m" = POST ] && [ -z "$_fl" ] && [ -n "$_in" ] && case "$_p" in */blobs) false ;; */refs) [ "$(grep -c . "$_in")" = 1 ] && grep -qxE '[{]"ref":"refs/heads/vid-plan","sha":"[0-9a-f]{40}"[}]' "$_in" ;; *) true ;; esac ||
            gref "gh api on the git data endpoints in team-plan is -X POST --input <file> of git/trees, git/commits, or git/refs making refs/heads/vid-plan alone, no field (FP-P1 F-45)"
          else [ "${SPUB:-}" = yes ] && [ "$_m" = POST ] && [ -z "$_fl" ] && [ -n "$_in" ] || gref "gh api on the git data endpoints is allowed only in spec-publish: -X POST --input <file>, no field"; fi ;;
        "repos/$REPO/git/ref/heads/vid-plan")   # FP-P1 F-45: team-plan's read of its branch's head, a GET alone
          [ "${TPLAN:-}" = yes ] && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on the branch vid-plan's head is team-plan's read alone (a GET, no field)" ;;
        "repos/$REPO/git/refs/heads/vid-plan")   # FP-P1 F-45: team-plan's move of its branch, never forced
          [ "${TPLAN:-}" = yes ] && [ "$_m" = PATCH ] && [ -z "$_fl" ] && [ -n "$_in" ] && [ "$(grep -c . "$_in")" = 1 ] && grep -qxE '[{]"sha":"[0-9a-f]{40}","force":false[}]' "$_in" ||
            gref "gh api on the branch vid-plan is team-plan's move alone: -X PATCH --input <file> of a sha, not forced, no field" ;;
        "repos/$REPO/git/refs/heads/vid-spec/"*)   # GM-4 K13: spec-publish's move of its own branch, left by an earlier call, alone
          _q=${_p#"repos/$REPO/git/refs/heads/vid-spec/"}; case "$_q" in *[!0-9a-f]*|'') gref "not ViD's own spec branch: '$_p'" ;; esac
          [ "${SPUB:-}" = yes ] && [ "$_m" = PATCH ] && [ -z "$_fl" ] && [ -n "$_in" ] || gref "gh api on ViD's spec branch is allowed only in spec-publish: -X PATCH --input <file>, no field" ;;
        "repos/$REPO/issues/"[0-9]*/sub_issues) _q=${_p#repos/$REPO/issues/}; case "${_q%/sub_issues}" in *[!0-9]*) gref "not an issue's sub-issues: '$_p'" ;; esac   # GM-1 S6: a GET alone
          # GM-2 T3: or, in tw-post's first post in the form alone, -X POST of one -F field, sub_issue_id=<an issue id>
          # BL2-3 §6: or the parent's link of an issue ViD made in GitHub manual, under PARENTPOST, the same one field
          if [ "$_m" = POST ] && { [ "${FORMPOST:-}" = yes ] || [ "${PARENTPOST:-}" = yes ]; }; then [ "$_fn" = 1 ] && case "$_fv" in sub_issue_id=*[!0-9]*|sub_issue_id=) false ;; sub_issue_id=*) true ;; *) false ;; esac || gref "gh api -X POST on an issue's sub-issues takes one field, -F sub_issue_id=<an issue id>"
          else [ -z "$_fl" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on an issue's sub-issues is allowed as a read alone (a GET, no field), or as tw-post's link of a first post in the form, or the parent's link of the team's rules"; fi ;;
        "repos/$REPO/issues/"[0-9]*/dependencies/blocked_by) _q=${_p#repos/$REPO/issues/}; case "${_q%/dependencies/blocked_by}" in *[!0-9]*) gref "not an issue's blocked-by links: '$_p'" ;; esac   # GM-2 T3
          [ "${FORMPOST:-}" = yes ] && [ "$_m" = POST ] && [ "$_fn" = 1 ] && case "$_fv" in issue_id=*[!0-9]*|issue_id=) false ;; issue_id=*) true ;; *) false ;; esac || gref "gh api on an issue's blocked-by links is allowed only as tw-post's link of a first post in the form: -X POST, one field, -F issue_id=<an issue id>" ;;
        "repos/$REPO/issues?"*)   # EW-4.1: the open watch issues read whole, a GET of this one path alone, in the watch read alone
          # CALL-COST §5.4 (part 8): or the change probe's GET of the newest updated issue or pull request, under PROBEREAD alone
          # READ-DELTA: or the read's GET of every item updated since a time (dchq), under DELTAREAD alone
          { [ "${WATCHREAD:-}" = yes ] && [ "$_p" = "repos/$REPO/issues?labels=$(wenc)&state=open&per_page=100" ] || { [ "${PROBEREAD:-}" = yes ] && [ "$_p" = "repos/$REPO/issues?$PROBEQ" ]; } ||
            { [ "${DELTAREAD:-}" = yes ] && case $_p in "repos/$REPO/issues?state=all&sort=updated&direction=desc&since="[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z"&per_page=100") true ;; *) false ;; esac; }; } && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on the issues list is allowed as the watch read's GET of the watch label's open issues alone, the change probe's of the newest updated item, or the read's of the items updated since a time, not '$_p'" ;;
        # DEC-2: the comments of every issue and pull request updated since a time, a GET, in look-read alone
        "repos/$REPO/issues/comments?since="[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z"&per_page=100")
          [ "${LOOKREAD:-}" = yes ] && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on the repository's comments is allowed as look-read's GET alone, not '$_p'" ;;
        "repos/$REPO/issues/"[0-9]*/comments) case "${_p#repos/$REPO/issues/}" in *[!0-9]*/comments|*/*/comments) gref "not an issue's comments: '$_p'" ;; esac   # PD §2.4: registry-sync's read alone, a GET; EW-4.1: and the watch read's of a log
          { [ "${REGREAD:-}" = yes ] && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; }; } || { [ "${WATCHREAD:-}" = yes ] && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; }; } || { [ "${PAGEREAD:-}" = yes ] && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; }; } || gref "gh api on an issue's comments is allowed as registry-sync's read, the watch read's (EW-4.1) and the round read's page read (FP-P3 R4) alone (a GET, no field)" ;;
        "repos/$REPO/issues/"[0-9]*) case "${_p#repos/$REPO/issues/}" in *[!0-9]*) gref "not an issue: '$_p'" ;; esac   # GM-2 T3: the issue's id, a read alone
          [ -z "$_fl" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on an issue is allowed as a read alone (a GET, no field)" ;;
        # GM-4 K13: the stamp file in the code repository's spec folder, at main's commit, a read alone, in spec-stamp only
        # BL2-3 §4: or rules-read's of a file of main's tree, at main's commit (RMN), its path with no ? and no #
        "repos/$REPO/contents/"*) _q=${_p#"repos/$REPO/contents/"}; _q=${_q%"?ref=$RMN"}
          if [ "${RULEREAD:-}" = yes ]; then [ -n "$RMN" ] && [ "$_p" = "repos/$REPO/contents/$_q?ref=$RMN" ] && case $_q in ''|*'?'*|*'#'*) false ;; *) true ;; esac && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on the code repository's contents in rules-read is a GET of a file at main's commit alone, not '$_p'"
          else [ "${STAMPREAD:-}" = yes ] && [ -n "${SPF:-}" ] && [ -n "${SMN:-}" ] && [ "$_p" = "repos/$REPO/contents/$SPF?ref=$SMN" ] && [ -z "$_fl" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on the code repository's contents is allowed as spec-stamp's read of the stamp file alone, not '$_p'"; fi ;;
        "repos/${SPEC:-}/collaborators?per_page=100")   # RECORDS-REPO R1: who can open the spec repository, records-place's read alone, a GET
          [ "${COLREAD:-}" = yes ] && [ -n "${SPEC:-}" ] && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on a repository's collaborators is records-place's read of the spec repository alone (a GET, no field)" ;;
        "repos/$REPO/rules/branches/main")   # BL2-3 §4: rules-read's read of main's branch rules, a GET alone
          [ "${RULEREAD:-}" = yes ] && [ -z "$_fl" ] && [ -z "$_in" ] && { [ -z "$_m" ] || [ "$_m" = GET ]; } || gref "gh api on main's branch rules is rules-read's read alone (a GET, no field)" ;;
        "repos/$REPO/issues/comments/"[0-9]*) case "${_p##*/}" in *[!0-9]*) gref "not an issue comment: '$_p'" ;; esac
        [ "$_m" = PATCH ] || gref "gh api on an issue comment is allowed for its edit alone (-X PATCH)" ;; *) gref "gh api is allowed for the milestone, sub-issue and issue comment edit endpoints, the sub-issues read, and GitHub manual's issue id read and its sub-issue and blocked-by links only, not '$_p'" ;; esac; fi ;;
    *) gref "gh $1 ${2:-} is not on the allow-list" ;;
  esac; fi
  # TDL-12: no path of this machine goes out in a body: the owner's words, a change's cause among them, are posted as they were given (lib.sh MPF). A
  # question of the dev side quoted under `RM: ` stays, as its answer is known by it, and so does a ~/ path in a ticket
  case "${W:+$1 ${2:-}}" in 'issue create'|'issue edit'|'issue comment'|'pr create'|'pr edit'|'pr comment') _bf=''; _s=''; for _a in "$@"; do [ -z "$_s" ] || { _bf=$_a; break; }; [ "$_a" != --body-file ] || _s=1; done
    if [ -f "$_bf" ] && grep -qF -e "${HOME:-/dev/null}" -e "$PWD" -e '~/' -e /Volumes/ -e /private/ -e /var/folders/ "$_bf"; then _s=''; case "$2" in comment) head -n 1 "$_bf" | grep -q '^Ticket #' || _s=1 ;; esac
      awk -v til="$_s" "$MPF"' NR == 1 && /^RM: / { print; next } { print unpath($0, til) }' "$_bf" > "$W/npb" || gref 'the words to post could not be read'
      _k=$#; while [ "$_k" -gt 0 ]; do _a=$1; shift; [ "$_a" != "$_bf" ] || _a=$W/npb; set -- "$@" "$_a"; _k=$((_k - 1)); done; fi ;; esac
  for _a in "$@"; do case "$_a" in token|--with-*) gref 'a token is never asked for, printed, passed or stored' ;; esac; done
  # BL2-3 §5: in GitHub manual with the team's rules (pron), an issue or pull request of the kind its caller names (PKIND) is checked
  # against the title and section rules of its post and family before it is made, a breach refusing the call, and given one --label a
  # label rule; any other call, every edit among them, and a create with no such PKIND (the registry, the watch board) as it is
  case "$1 ${2:-}" in 'issue create'|'pr create') case ${PKIND:-} in ticket|spec-ticket|ask|pr) if pron; then
    _ti=''; _bf=''; _bt=''; _s=''; for _a in "$@"; do if [ -n "$_s" ]; then case $_s in t) _ti=$_a ;; f) _bf=$_a ;; b) _bt=$_a ;; esac; _s=''; continue; fi
      case $_a in --title) _s=t ;; --body-file) _s=f ;; --body) _s=b ;; esac; done
    printf '%s\n' "$_ti" > "$W/pkt"; if [ -n "$_bf" ]; then cp "$_bf" "$W/pkb"; else printf '%s\n' "$_bt" > "$W/pkb"; fi
    sh "$HERE/post-rules.sh" check "$PKIND" "$W/pkt" "$W/pkb" > "$W/pkc" 2>&1 || gref "$(paste -sd '|' "$W/pkc" | sed 's/|/; /g') — nothing posted"
    for _l in $(prrules "$PKIND" label); do set -- "$@" --label "$_l"; done; fi ;; esac ;; esac
  [ -z "${VCF:-}" ] || { printf 'gh %s %s\n' "$1" "${2:-}" >> "$VCF/count" 2>/dev/null || :; gpost "$@"; }   # call-cost part 4: the call's count (gct); part 8: what it posts (gpost)
  if [ -n "${AUTHK:-}" ] && [ "$1" != auth ]; then   # C6: the sign-in kept for the call; a call failing in sign-in's words has it checked
    _he=$W/ghe; _hr=0   # one name: github.sh makes its gh calls one at a time; written back by the shell, no program started
    if [ "${SPX:-}" = yes ]; then keeperr gh "$@" 2> "$_he" || _hr=$?; else gh "$@" 2> "$_he" || _hr=$?; fi
    while IFS= read -r _hl || [ -n "$_hl" ]; do printf '%s\n' "$_hl"; done < "$_he" >&2; [ "$_hr" = 0 ] || { : > "$W/netfail"; signchk "$_he"; }; return "$_hr"; fi
  if [ "${SPX:-}" = yes ]; then keeperr gh "$@"; return; fi   # FB-2 B1: in spec-publish, its reply kept
  gh "$@"
}
# signchk <a failed call's words> (call-cost part 4, C6): when they speak of signing in (gh's advice to log in, a 401, bad credentials),
# or when GitHub gave no answer, gh auth status, once a process, with auth()'s tries (signnow, ghauth); one saying no account is signed in ends the sign-in kept for the call (the folder's
# auth removed) and keeps its words in $W/signout, whichever subshell made the call: the call's own failure stands, and the refusal it
# leads to is auth()'s, gh's words first (gref, signref), as is any later gh call of the process, made no more. Any other answer
# (the network, the machine, after those tries) ends it too and refuses the process's next gh call as auth() does (authref); the refusal
# the failed call led to stays its own, so spec-publish's unfinished call stays exit 5 (FB-2 B1)
signchk() { grep -qiE 'gh auth login|HTTP 401|Bad credentials|not logged in|authentication (failed|required)' "$1" || ! grep -qE 'HTTP [0-9]{3}|GraphQL|[Cc]ould not resolve to|[Nn]ot [Ff]ound|no repository' "$1" || return 0; signnow; }
# (call-cost part 8: the failed call's reply, $W/gfail, kept across the check, whose own gh call in spec-publish would remove it)
signnow() { [ -n "$AUTHK" ] && [ ! -f "$W/signchk" ] || return 0; : > "$W/signchk"; _sg=''; [ ! -f "$W/gfail" ] || { mv -f "$W/gfail" "$W/gfail.sn"; _sg=1; }
  _sr=0; ghauth "$W/sa" || _sr=1; [ -z "$_sg" ] || mv -f "$W/gfail.sn" "$W/gfail"; [ "$_sr" = 1 ] || return 0   # auth()'s tries
  if grep -q 'not logged into any' "$W/sa"; then mv "$W/sa" "$W/signout"; else mv "$W/sa" "$W/authfail"; fi; [ -z "$VCF" ] || rm -f "$VCF/auth"; }
# auth (low-1, R4): one of three refusals — gh not on PATH; gh's words say no account is signed in; else a neutral line, as gh prints its login advice for a network failure too
# (FB-2 B1: in spec-publish the neutral line is the call unfinished, exit 5; the login's stays a refusal, $W/gfail removed first)
# ghauth <file> (FIX-BATCH-T2 OW-2): gh auth status up to three times, VID_NET_WAIT seconds (10) apart, the last try's words in the file;
# a logged-out answer ends it at once, and so does a try stopped at its time limit (PH-1). auth(), access and share-login each keep their own words and exit
ghauth() { _ga=1; while :; do ghc auth status > "$1" 2>&1 && return 0; [ $? != 124 ] || [ -z "$NETON" ] || return 1; grep -q 'not logged into any' "$1" && return 1; [ "$_ga" -lt 3 ] || return 1
  _ga=$((_ga + 1)); sleep "${VID_NET_WAIT:-10}"; done; }
# Call-cost part 4 (C6): inside a call the sign-in the connect checked, its words kept in the call's folder (lib.sh vcf), is this
# process's (AUTHK), with no call; outside one, or with none kept, gh auth status as before, its words kept in the folder when there is one
auth() { if [ -n "$NETON" ]; then net_has gh; else command -v gh > /dev/null 2>&1; fi || gref "gh is not found on this machine's PATH: install it, or put it on PATH; signing in is not the problem"
  if [ -n "$VCF" ] && [ -s "$VCF/auth" ]; then AUTHK=yes; AUTHF=$VCF/auth; return 0; fi
  [ -z "$NOAUTH" ] || { AUTHK=yes; return 0; }   # CALL-COST §5.4 (part 8): no gh auth status first; a call that fails has it checked (signchk)
  ghauth "$W/auth" && { [ -z "$VCF" ] || put "$VCF/auth" < "$W/auth" 2>/dev/null || :; } || { sed 's/^/    /' "$W/auth" >&2; ! grep -q 'not logged into any' "$W/auth" || { rm -f "$W/gfail"; gref 'gh auth status fails — log in with gh auth login (ViD never handles a token)'; }
    gref 'gh auth status failed (its words above); it may not be the login: check the network and the machine'"'"'s load, then run gh auth status by hand'; }; }
cg() { git --git-dir=.vid/code -c log.showSignature=false "$@"; }   # ViD's copy of the code repository's reports and commits
# FB-3 A1.4: ownrefs, each of ViD's own reviews as a report. A folder .vid/decide/review/<id>/ holding grade.txt or sorted.txt is the local
# ref vid-results/<id> of .vid/code, that folder with those files alone, in a commit of ViD's whose message is `vid-own` and whose time is
# fixed, so the same record is the same commit and no report of DevAgent's or a team's is ever older than it; it stands in place of a
# branch of that name. One whose record is gone is dropped. No .vid/code: nothing, the next fetch makes them. $W/own, their ids
ownrefs() { ls .vid/decide/review/*/grade.txt .vid/decide/review/*/sorted.txt 2>/dev/null | sed 's|^\.vid/decide/review/||; s|/[^/]*$||' | grep -xE '[A-Za-z0-9._-]+' | sort -u > "$W/own" || :
  [ -d .vid/code ] || return 0
  cg for-each-ref --format='%(refname:lstrip=3) %(contents:subject)' refs/heads/vid-results/ | sed -n 's/ vid-own$//p' | grep -vxFf "$W/own" > "$W/owd" || :; while read -r i; do cg update-ref -d "refs/heads/vid-results/$i" || return 1; done < "$W/owd"
  while read -r i; do { for f in grade.txt sorted.txt; do [ ! -f ".vid/decide/review/$i/$f" ] || printf '100644 blob %s\t%s\n' "$(cg hash-object -w --stdin < ".vid/decide/review/$i/$f")" "$f"; done; } > "$W/owt"
    t=$(cg mktree < "$W/owt") && t=$(printf '040000 tree %s\t%s\n' "$t" "$i" | cg mktree) && n=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_AUTHOR_DATE=2000-01-01T00:00:00Z GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid GIT_COMMITTER_DATE=2000-01-01T00:00:00Z cg commit-tree "$t" -m vid-own) && cg update-ref "refs/heads/vid-results/$i" "$n" || return 1; done < "$W/own"; }
codekey() { [ -f ARCHITECTURE.md ] && sed -n '/^```vid-code[[:space:]]*$/,/^```[[:space:]]*$/p' ARCHITECTURE.md | sed -n "s/^$1:[[:space:]]*//p" | head -n 1 | sed 's/[[:space:]]*$//'; }
kv() { printf '%s\n' "$1" | tr ' ' '\n' | sed -n "s/^$2=//p" | head -n 1; }
# GM-4 K13: spdest, where spec-publish puts the export: SP the folder (spec-path:, docs/specs while missing, no trailing /; FP-P1
# F-40: in GitHub manual a first publish with it missing is refused, so docs/specs there is a folder published into already), SS the
# stamp inside it (spec-stamp:, written with or without the folder's name; empty for none). spdone <12 hex>: the newest
# spec-published line names that export, that folder and that stamp, so a changed folder or stamp is published again
spdest() { SP=$(twkey spec-path); SP=${SP:-docs/specs}; SP=${SP%/}; SS=$(twkey spec-stamp); SS=${SS#"$SP"/}; }
spdone() { spdest; _sl=$(grep '^spec-published ' .vid/tw/log 2>/dev/null | tail -n 1 || true); [ -n "$_sl" ] && [ "$(kv "$_sl" export)" = "$1" ] && [ "$(kv "$_sl" path)" = "$SP" ] && [ "$(kv "$_sl" stamp)" = "${SS:--}" ]; }
# spplain: the spec folder (spdest's SP) is a plain path from the code repository's top
spplain() { case "$SP" in ''|/*|.|..|./*|../*|*/../*|*/..|*/.|*/./*|*//*|*[!A-Za-z0-9._/-]*) return 1 ;; esac; }
# gw: GitHub's reply to the last git data call ($W/gde), in brackets
gw() { _g=$(ghwhy "$W/gde"); if [ -n "$_g" ]; then printf ' (GitHub: %s)' "$_g"; elif [ -n "${1:-}" ]; then printf ' (GitHub made %s, the export'"'"'s is %s)' "$1" "$2"; else printf ' (GitHub gave no reply)'; fi; }
# FB-3 B1: fold <tree>: $W/fold, the folder's files at that tree of the code repository, `<blob id>\t<path from the folder>`, names and
# ids alone (GETs, down to the folder and then whole); empty when the folder is not there
fold() { FT=$1; : > "$W/fold"; for _c in $(printf '%s\n' "$SP" | tr / '\n'); do FT=$(ghc api "repos/$REPO/git/trees/$FT" --jq ".tree[] | select(.path == \"$_c\" and .type == \"tree\") | .sha" 2> "$W/gde") || spfail "the folder $SP could not be read$(gw) — nothing posted; the next call reads it"; [ -n "$FT" ] || return 0; done
  ghc api "repos/$REPO/git/trees/$FT?recursive=1" --jq "$FOQ" > "$W/fold" 2> "$W/gde" || spfail "the folder $SP could not be read$(gw) — nothing posted; the next call reads it"
  [ "$(head -n 1 "$W/fold")" != truncated ] || gref "the folder $SP holds more files than GitHub lists in one read — nothing posted"; }
FOQ='(if .truncated then "truncated" else empty end), (.tree[] | select(.type == "blob") | [.sha, .path] | @tsv)'
# FB-3 B1: BYH, a spec-published line of the team's own publish (by=hand stands before the words, so no words of the owner's read as it)
BYH='^spec-published pr=[^ ]+ export=[^ ]+ path=[^ ]+ stamp=[^ ]+ at=[^ ]+ by=hand( |$)'
num_of_url() { sed -n 's#.*/\([0-9][0-9]*\)$#\1#p' | tail -n 1; }
mapline() { [ -f .vid/tickets/map ] && awk -v w="$1" -v k="$2" -v v="$3" 'function g(x,  i) { for (i = 2; i <= NF; i++) if (index($i, x "=") == 1) return substr($i, length(x) + 2); return "" } $1 == w && g(k) == v { l = $0 } END { print l }' .vid/tickets/map; }
# BL2-3 §4, §7: the team's rules for ViD's posts, read. RTQ, main's whole tree, each file's id, path and size (names and ids alone);
# rcand <spec folder or nothing>: of those lines in, the candidate files out (§4 step 2), as they came, letter case ignored, each `*`
# within one folder; the spec folder's README only with one repository. rsp: that folder, with `layout: one`, else nothing
RTQ='(if .truncated then "truncated" else empty end), (.tree[] | select(.type == "blob") | [.sha, .path, .size] | @tsv)'
rcand() { awk -F'\t' -v sp="$(lc "${1:-}")" '{ p = tolower($2) }
  p ~ /^(\.github\/|docs\/)?(contributing|pull_request_template)[^\/]*$/ || p ~ /^\.github\/(pull_request_template|issue_template)\/[^\/]+$/ ||
  p ~ /^\.github\/issue_template[^\/]*$/ || p ~ /^\.github\/workflows\/[^\/]+$/ ||
  (sp != "" && index(p, sp "/readme") == 1 && substr(p, length(sp) + 2) !~ /\//)'; }
rsp() { [ "$(twkey layout)" = one ] || return 0; spdest; printf '%s' "$SP"; }
renc() { printf '%s' "$1" | sed 's/%/%25/g; s/ /%20/g; s/#/%23/g; s/?/%3F/g'; }   # a path in a contents GET
# rdiff <tree lines>: the paths whose rules may have changed against the record (.vid/tw/post-rules' `source <path> <id>` lines), in
# order: a source whose id differs or that is gone, and a candidate that is no source, unless the last read left it out at that id
# (.vid/tw/rules-src/@left, too large or past the count: no record can name it)
rdiff() { rcand "$(rsp)" < "$1" > "$W/rdc"; { cat .vid/tw/rules-src/@left 2>/dev/null || :; } > "$W/rdl"
  awk -F'\t' -v SR=.vid/tw/post-rules 'BEGIN { while ((getline l < SR) > 0) { sub(/\r$/, "", l); n = split(l, x, "\t"); if (n >= 3 && x[1] == "source") { sub(/[ \t]+$/, "", x[3]); S[x[2]] = x[3] } } }
    FILENAME == ARGV[1] { L[$2] = $1; next } FILENAME == ARGV[2] { T[$2] = $1; next }
    !($2 in S) && L[$2] != $1 { D[$2] = 1 }
    END { for (p in S) if (!(p in T) || T[p] != S[p]) D[p] = 1; for (p in D) print p }' "$W/rdl" "$1" "$W/rdc" | LC_ALL=C sort; }
# RCQ (§7): the names of the checks that failed on a pull request, from gh pr view --json statusCheckRollup
RCQ='.statusCheckRollup[] | select(((.conclusion // "") | test("^(FAILURE|TIMED_OUT|ACTION_REQUIRED|STARTUP_FAILURE)$")) or ((.state // "") | test("^(FAILURE|ERROR)$"))) | (.name // .context)'
# rulesq <the round read's lines> (§7): in GitHub manual, .vid/round/rules written whole: with a record, `rules-differ TAB <path>…` (rdiff),
# its tree read once for each main and record (.vid/round/rules-at), else the line kept; with or without one, `rules-check-failed TAB #<p>
# TAB <check>…` while ViD's own publish (the newest spec-published line not by=hand) is open in the read. A read that fails leaves both
# files as they were, said on stderr alone: the round read stands
rulesq() { manual || return 0; mkdir -p .vid/round; : > "$W/rq"; _rk=''
  if [ -f .vid/tw/post-rules ]; then _rm=$(sed -n 1p .vid/round/code-main 2>/dev/null); _rk="$_rm $(git hash-object .vid/tw/post-rules) $(rsp)"
    if [ "$(cat .vid/round/rules-at 2>/dev/null)" = "$_rk" ] || ! printf '%s' "$_rm" | grep -qE '^[0-9a-f]{40}$'; then { grep "^rules-differ	" .vid/round/rules 2>/dev/null || :; } > "$W/rq"; _rk=''
    else RULEREAD=yes; ghc api "repos/$REPO/git/trees/$_rm?recursive=1" --jq "$RTQ" > "$W/rqt" 2> "$W/e" || { RULEREAD=''; echo "ViD github: the team's files could not be listed, the rules' comparison waits for the next read: $(ghwhy "$W/e")" >&2; return 0; }; RULEREAD=''
      [ "$(head -n 1 "$W/rqt")" != truncated ] || { echo "ViD github: main holds more files than GitHub lists in one read: the rules' comparison is not made" >&2; return 0; }
      tr -d '\r' < "$W/rqt" > "$W/rqu"; rdiff "$W/rqu" | paste -sd '\t' - | sed -n '/./s/^/rules-differ	/p' > "$W/rq"; fi; fi
  _pp=$(awk -v BYH="$BYH" '{ p = index($0, " words=\""); l = p ? substr($0, 1, p - 1) : $0 } l ~ /^spec-published pr=[0-9]+ / && l !~ BYH { v = l; sub(/^spec-published pr=/, "", v); sub(/ .*/, "", v) } END { print v }' .vid/tw/log 2>/dev/null)
  if [ -n "$_pp" ] && awk -F'\t' -v p="$_pp" '$1 == "open" && $2 == p { f = 1 } END { exit !f }' "$1"; then
    ghc pr view "$_pp" -R "$REPO" --json statusCheckRollup --jq "$RCQ" > "$W/rqc" 2> "$W/e" || { echo "ViD github: the checks on #$_pp could not be read, the rules' comparison waits for the next read: $(ghwhy "$W/e")" >&2; return 0; }
    tr -d '\r' < "$W/rqc" | grep . | LC_ALL=C sort -u | paste -sd '\t' - | sed -n "/./s/^/rules-check-failed	#$_pp	/p" >> "$W/rq"; fi
  put .vid/round/rules < "$W/rq"; [ -z "$_rk" ] || printf '%s\n' "$_rk" | put .vid/round/rules-at; }
planner() {
  [ -f .vid/RUN-STATE.md ] || gref "the planner's subcommands run in ViD's repository (no .vid/RUN-STATE.md here)"
  REPO=$(codekey repo); PFX=$(codekey labels-prefix); [ -n "$REPO" ] || { REPO=$(twkey repo); PFX=$(twkey labels-prefix); }; [ -n "$REPO" ] || gref "ARCHITECTURE.md's vid-code block names no repo: <owner>/<name>"
  auth
}
devagent() {
  _t=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P)
  if [ -d "$_t/.vid" ]; then
    if grep -q '^mode:[[:space:]]*tickets' "$_t/.vid/RUN-STATE.md" 2>/dev/null; then gref "DevAgent's subcommands are refused here: this checkout's RUN-STATE says mode: tickets — the planner's repository"; fi
    gref "DevAgent's subcommands are refused in a folder holding ViD's .vid/ — DevAgent works in a plain clone of the code repository"
  fi
  auth
  REPO=$(cat "$(git rev-parse --git-dir 2>/dev/null)/vid/repo" 2>/dev/null)
}
devagent_repo() { [ -n "$REPO" ] || gref "this clone has no .git/vid/repo, which names its repository"; }
GD() { git rev-parse --absolute-git-dir; }
# v0.26.10.12.3 (R2, R7–R9): the ticket writer's — its settings (.vid/tw/settings), its log line
twlog() { mkdir -p .vid/tw; printf '%s\n' "$1" >> .vid/tw/log; [ -z "${VCF:-}" ] || case $1 in 'asked '[0-9]*|'published '[0-9]*) _tp=${1#* }; gpn "${_tp%% *}" ;; esac; }   # call-cost part 8: an issue made, posted (gpost)
# mkrepo <key> <name> (FB-2 A1): a repository the setup names. Missing, made by `gh repo create <name> --private`, with no README, so
# empty, and `<key> <name> created`; present, the spec and state repositories must be private (else return 2) and the code
# repository (repo) is used as it is, `<key> <name> exists`. MKD says which; a make that fails returns 1. MKREPO, the allow list's
# one switch for repo create, is set here alone, to this name
# RECORDS-REPO: one that exists and is to hold ViD's records or the early copy (the keys state-repo and copy) is read first (oth), before its
# line; the early copy (copy) writes no line, as .vid/tw/ would mark a project of GitHub's; nor does the spec's home (spec-home), whose line
# home-setup writes last; nor a review's (review), kept in its round's own records
mkrepo() { MKD=exists; if ghc repo view "$2" --json name --jq .name > /dev/null 2>&1; then
    [ "$1" = repo ] || [ "$(ghc repo view "$2" --json isPrivate --jq .isPrivate 2>/dev/null)" = true ] || return 2; case $1 in state-repo|copy|spec-home) oth "$2" ;; esac
    case $1 in copy|spec-home|review) ;; *) twlog "$1 $2 exists at=$(now)" ;; esac; return 0; fi
  MKREPO=$2 ghc repo create "$2" --private > /dev/null || return 1; MKD=created; case $1 in copy|spec-home|review) ;; *) twlog "$1 $2 created at=$(now)" ;; esac; }
# oth <owner/name> (RECORDS-REPO §2): a repository that exists, before ViD puts anything of its own there: each branch and tag is the
# project's or ViD's, else a refusal naming up to three. main: at a commit of this project's history, or with no files in it; the records
# branch: with the records this folder last saved or restored in its history, or, in a move (OTHR move), at a commit of them; the lock
# branch and ViD's posted console (cpost) beside such records; for the spec's home (OTHR home), beside such a main or none, the branches
# vid/… and vid-kept/…. OTHR no: not read (the old spec repository of FB-3 B2; a move past its first steps). OTHR is set in this file alone
oth() { [ "$OTHR" != no ] || return 0; _ou=$(ghc repo view "$1" --json url --jq .url) && [ -n "$_ou" ] || gref "no access to $1"
  gn git ls-remote --heads --tags --refs "$_ou" > "$W/or" 2> "$W/oe" || gref "the branches of $1 could not be read: $(ghwhy "$W/oe")"; [ -s "$W/or" ] || return 0
  _oq=$W/oq; rm -rf "$_oq"; git init -q --bare "$_oq"; _sa=$(cat .vid/state-at 2>/dev/null || true); _om=''; _os=''
  _oc=$(awk '$2 == "refs/heads/main" { print $1 }' "$W/or"); if [ -n "$_oc" ]; then
    if git cat-file -e "$_oc^{commit}" 2>/dev/null && { git merge-base --is-ancestor "$_oc" HEAD 2>/dev/null || [ -n "$(git for-each-ref --contains "$_oc" 2>/dev/null | head -n 1)" ]; }; then _om=1
    else gn git --git-dir="$_oq" fetch -q --depth=1 "$_ou" refs/heads/main 2>/dev/null || gref "the branches of $1 could not be read"; [ "$(git --git-dir="$_oq" rev-parse 'FETCH_HEAD^{tree}')" != "$(git hash-object -t tree /dev/null)" ] || _om=1; fi; fi
  _oc=$(awk '$2 == "refs/heads/vid-state/records" { print $1 }' "$W/or"); if [ -n "$_oc" ] && [ -n "$_sa" ]; then
    if [ "$OTHR" = move ] && _ov=$(vrec) && git --git-dir="$_ov" merge-base --is-ancestor "$_oc" "$_sa" 2>/dev/null; then _os=1
    else rm -rf "$_oq"; git init -q --bare "$_oq"; gn git --git-dir="$_oq" fetch -q "$_ou" refs/heads/vid-state/records 2>/dev/null || gref "the branches of $1 could not be read"; ! git --git-dir="$_oq" merge-base --is-ancestor "$_sa" "$_oc" 2>/dev/null || _os=1; fi; fi
  _oh=''; [ "$OTHR" != home ] || { [ -z "$_om" ] && grep -q 'refs/heads/main$' "$W/or"; } || _oh=1
  awk -v m="$_om" -v s="$_os" -v h="$_oh" '{ r = $2 } r == "refs/heads/main" && m != "" { next } h != "" && r ~ /^refs\/heads\/vid(-kept)?\// { next } r ~ /^refs\/heads\/vid-state\/(records|lock|console)$/ && s != "" { next }
    { if (++n > 3) next; t = r ~ /^refs\/tags\// ? "tag" : "branch"; sub(/^refs\/(heads|tags)\//, "", r); o = o (n > 1 ? ", " : "") t " " r } END { if (n) print o (n > 3 ? " and " n - 3 " more" : "") }' "$W/or" > "$W/ox"
  [ ! -s "$W/ox" ] || gref "$1 holds things that are not ViD's ($(cat "$W/ox")): name another, or a new one"; }
# The spec's home (SPEC-ON-GITHUB part 1): the private repository spec-home: names, its main the spec, vid/<x> the project's refs/vid/<x>, and
# vid/in-charge one file, `in-charge`, the lines of .vid/tw/in-charge less the words, then `state-repo: <where the records are saved>`, `spec-contract:
# <number>` and `stages-closed: <each stage closed or deployed, or ->`.
# homeof [<a tw folder>]: HM, the home in use there: the setting's name, once .vid/tw/log holds its line (home-setup, home-open), else exit 1, with no process
# started where the setting is not there. .vid/home-at (this folder's, never saved), what this folder left on the home: `home <name>`, `head <commit>`, `refs <checksum of hk>`, `who
# <checksum of hwho>` (each - when the home is not known to hold it), and `at <commit> <branch>` a branch. hat <field>: that field for HM.
# hk: HEAD, then each refs/vid/*, as the records' home.head holds them. hwho: the in-charge file as this folder's records make it
homeof() { _ho=${1:-.vid/tw}; HM=''; while IFS= read -r _hl || [ -n "$_hl" ]; do case $_hl in spec-home:*) HM=1; break ;; esac; done 2>/dev/null < "$_ho/settings" || :; [ -n "$HM" ] || return 1; HM=$(sed -n 's/^spec-home:[[:space:]]*//p' "$_ho/settings" 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')
  [ -n "$HM" ] && awk -v n="$(lc "$HM")" '$1 == "spec-home" && tolower($2) == n && ($3 == "made" || $3 == "exists") { f = 1 } END { exit !f }' "$_ho/log" 2>/dev/null || { HM=''; return 1; }; }
hsum() { cksum | tr ' ' :; }
hk() { git rev-parse HEAD && git for-each-ref --format='%(objectname) %(refname)' refs/vid/; }
hkey() { sed -n 's/ words=.*//; /^in-charge /p' "$1" 2>/dev/null || :; }
hwho() { hkey .vid/tw/in-charge; _hw=$(skey state-repo); [ -n "$_hw" ] || _hw=$(skey spec-repo); [ -z "$_hw" ] || echo "state-repo: $_hw"; echo "spec-contract: $SPECCONTRACT"; echo "stages-closed: $(stclosed | paste -sd ' ' - | grep . || echo -)"; }   # the two last: SPEC-ON-GITHUB part 2, R8
hatof() { [ -f .vid/home-at ] && [ "$(sed -n 's/^home //p' .vid/home-at)" = "$(lc "$HM")" ]; }
hat() { ! hatof || sed -n "s/^$1 //p" .vid/home-at; }
hatput() { { echo "home $(lc "$HM")"; echo "head $1"; echo "refs $2"; echo "who $3"; sed 's/^/at /' "$4"; } > "$W/hap" && mkdir -p .vid && put .vid/home-at < "$W/hap" || gref '.vid/home-at could not be written'; }
# hread <owner/name>: HU its address, HPR true when it is private, one gh repo view, or none when the call keeps them; exit 1 unread, GitHub's words in $W/hve
hread() { _ht=$(printf '\t'); if _hv=$(rkept "$1" 3 2); then :; else _hv=$(ghc repo view "$1" --json isPrivate,url --jq '"\(.isPrivate)\t\(.url)"' 2> "$W/hve") && [ -n "${_hv#*"$_ht"}" ] || return 1
    rkeep "$1" "${_hv#*"$_ht"}" "${_hv%%"$_ht"*}" -; fi; HPR=${_hv%%"$_ht"*}; HU=${_hv#*"$_ht"}; }
# hscr: HR, a scratch repository that also reads the project's objects, so no hook runs and nothing is left in the project. hfetch: every branch of
# the home there, under refs/home/; $W/hfound `<commit> <branch>` a line, by one read
hscr() { HR=$W/hr; rm -rf "$HR"; git init -q --bare "$HR" && { ! git rev-parse --git-dir > /dev/null 2>&1 || ( cd "$(git rev-parse --git-path objects)" && pwd -P ) > "$HR/objects/info/alternates"; } || gref 'a scratch repository could not be made'; }
hfetch() { gn git --git-dir="$HR" fetch -q --no-tags "$HU" '+refs/heads/*:refs/home/*' 2> "$W/hfe" || return 1; git --git-dir="$HR" for-each-ref --format='%(objectname) %(refname)' refs/home/ | sed 's# refs/home/# #' > "$W/hfound"; }
hfnd() { awk -v b="$1" '$2 == b { print $1 }' "${2:-$W/hfound}"; }   # hfnd <branch> [<file>]: its commit there
hanc() { git --git-dir="$HR" merge-base --is-ancestor "$1" "$2" 2>/dev/null; }
hempty() { [ "$(git --git-dir="$HR" rev-parse -q --verify "$1^{tree}")" = "$(git --git-dir="$HR" hash-object -t tree /dev/null)" ]; }
# hclaim: the in-charge file fetched ($W/hc; HC set when there is one). This delivery's: every line in this folder's record, and no other state
# repository named. Else someone else opened the home: the file is kept as it is in .vid/home-claim, for the next start, exit 1
hclaim() { HC=''; git --git-dir="$HR" show refs/home/vid/in-charge:in-charge > "$W/hc" 2>/dev/null || { rm -f .vid/home-claim; return 0; }; HC=1; hsaid "$W/hc"; hwho > "$W/hw"
  if { [ -z "$HCR" ] || [ "$(lc "$HCR")" = "$(lc "$(sed -n 's/^state-repo: //p' "$W/hw")")" ]; } && ! hkey "$W/hc" | grep -vxFf "$W/hw" > /dev/null; then rm -f .vid/home-claim; return 0; fi
  mkdir -p .vid && put .vid/home-claim < "$W/hc" || gref '.vid/home-claim could not be written'; return 1; }
# hsaid <an in-charge file>: HCL and HCD, the login and the time of its newest line, HCR its state repository, and HCW, what a person who is not that one is told
hsaid() { _hl=$(hkey "$1" | tail -n 1); HCL=$(kv "${_hl#in-charge }" since); HCD=$HCL; HCL=${_hl#in-charge }; HCL=${HCL%% *}; HCR=$(sed -n 's/^state-repo:[[:space:]]*//p' "$1" | head -n 1)
  if [ -n "$HCR" ]; then HCW="$HCL runs the delivery since ${HCD%%T*}: ask them for your change, or go on with it by /vid:vid-run $HCR"
  else HCW="$HCL opened the spec since ${HCD%%T*} to plan it. Do you take it over? What they planned and did not send stays on their machine."; fi; }
# A change to the spec by others (SPEC-ON-GITHUB part 2). chome: HM, the home this folder works with, and SPC, so its calls reach it alone: a spec
# folder's own (.vid/spec-folder: `home:`, `address:`, `login:` and `spec-contract:`, S-2's number, then S-2's newest `in-charge` line), else the delivery's, in use. chaddr: HU, its address
# chs2 <an in-charge file> <that main's PRD.md>: a spec folder may work with it: HCL who is in charge, SN its number, SS its closed stages; else refused. Each side knows its
# number and the one before, but for a spec whose header holds `detail:`: with that, the same number alone (SPEC-DETAIL-SPEC.md, R13). chput: the folder's own records from them
chome() { if [ -f .vid/spec-folder ]; then HM=$(sed -n 's/^home: //p' .vid/spec-folder | head -n 1); else homeof || HM=''; fi; [ -n "$HM" ] || gref 'no home of the spec on GitHub is in use here'; SPC=$HM; auth; }
chaddr() { if [ -f .vid/spec-folder ]; then HU=$(sed -n 's/^address: //p' .vid/spec-folder | head -n 1); else hread "$HM" || gref "the spec's home $HM could not be read: $(ghwhy "$W/hve")"; fi; [ -n "$HU" ] || gref "the address of $HM is not known"; }
chs2() { hsaid "$1"; [ -n "$HCL" ] || gref "nobody is in charge of the spec in $HM yet, so nobody could take a change in: ask whoever wrote it, or open it to plan it"
  SN=$(sed -n 's/^spec-contract: \([0-9][0-9]*\)$/\1/p' "$1" | head -n 1); [ -n "$SN" ] || gref "the delivery's ViD cannot take changes yet; it is updated first ($HCL is in charge)"
  _sd=1; [ "$SN" = "$SPECCONTRACT" ] || ! awk '/^## /{exit} /^detail:/{f = 1} END{exit !f}' "$2" || _sd=0
  [ "$SN" -le $((SPECCONTRACT + _sd)) ] || gref "$HM is worked with by a newer ViD (contract $SN, this one $SPECCONTRACT): update the plugin"; [ "$SN" -ge $((SPECCONTRACT - _sd)) ] || gref "the delivery's ViD is updated first: it knows contract $SN, this one $SPECCONTRACT ($HCL is in charge)"
  SS=$(sed -n 's/^stages-closed: \([0-9][0-9 ]*\)$/\1/p' "$1" | head -n 1); }
chput() { mkdir -p .vid/tw && printf 'home: %s\naddress: %s\nlogin: %s\nspec-contract: %s\n%s\n' "$HM" "$HU" "$ME" "$SN" "$(hkey "$W/hc" | tail -n 1)" | put .vid/spec-folder || gref 'the folder'"'"'s records could not be written'
  { grep -v ' | told by the home$' .vid/tw/handed 2>/dev/null; for _cs in $(printf %s "$SS" | tr ' ' '\n'); do echo "stage-closed $_cs | told by the home"; done; } > "$W/chh" || :; put .vid/tw/handed < "$W/chh" || gref 'the closed stages could not be written'; }
# chnum <n>: a pull request's number. CHQ: change-list's lines from GitHub's answer
# chsign: git as this account has it set up can make a commit, else the home does not open, and the two lines to type are said; and git asks for no password from
# here on, but fails. chpw: what git said of the home is that it cannot sign in there
chsign() { GIT_TERMINAL_PROMPT=0; export GIT_TERMINAL_PROMPT; git var GIT_COMMITTER_IDENT > /dev/null 2>&1 || gref 'git has no name and address for commits on this computer, and every draft of the spec is one. Type these two, with your own, and open it again: git config --global user.name "<your name>"; git config --global user.email "<your address>"'; }
chpw() { ! grep -qiE "could not read (Username|Password)|Authentication failed|terminal prompts disabled|Invalid username or (password|token)" "$1" || gref "$HM could not be read: git cannot sign in to GitHub on this computer, though gh can. Type gh auth setup-git, and open it again"; }
chnum() { case ${1:-} in ''|*[!0-9]*) gref "'${1:-}' is no change's number" ;; esac; }
CHF='number state title body lastEditedAt headRefName headRefOid baseRefName isCrossRepository author { login } comments(last: 50) { nodes { author { login } body createdAt lastEditedAt } }'
CHI='number state body createdAt author { login } comments(last: 50) { nodes { author { login } body createdAt lastEditedAt } }'   # an issue, S-12
CHQ='def t: (. // "") | tostring | gsub("\r"; "") | gsub("\t"; " "); def one: t | gsub("\n"; " "); .data.repository as $r | (["main", ($r.main.target.oid // "-")], (if ($r.open.totalCount // 0) > 30 then ["more", $r.open.totalCount] else empty end), ([$r.open.nodes[], $r.done.nodes[], ($r | to_entries[] | select(.key | test("^p[0-9]+$")) | .value | select(. != null))] | unique_by(.number) | .[] | . as $p | if (.headRefName | startswith("vid-change/")) and (.isCrossRepository | not) and .baseRefName == "main" then ["change", .number, (.author.login // "-"), .headRefOid, (.state | ascii_downcase), .headRefName], (if .lastEditedAt then ["edited", .number, .lastEditedAt] else empty end), (.body | t | split("\n")[] | ["body", $p.number, .]), (.comments.nodes[] | ["say", $p.number, (.author.login // "-"), (if .lastEditedAt then "edited" else "as-written" end), .createdAt, (.body | t | gsub("\n"; "\u0001"))]) elif .state == "OPEN" then ["other", .number, (.author.login // "-"), (.title | one)] else empty end), ([($r.asks.nodes // [])[], ($r | to_entries[] | select(.key | test("^i[0-9]+$")) | .value | select(. != null))] | unique_by(.number) | .[] | . as $p | select(.body | t | startswith("vid: wanted — ")) | ["wanted", .number, (.author.login // "-"), (.state | ascii_downcase), .createdAt], (.body | t | split("\n")[] | ["wbody", $p.number, .]), (.comments.nodes[] | ["wsay", $p.number, (.author.login // "-"), (if .lastEditedAt then "edited" else "as-written" end), .createdAt, (.body | t | gsub("\n"; "\u0001"))]))) | map(tostring) | join("\t")'
# hmine: HI, a commit with no parent holding this folder's in-charge file, in HR. hpush <wants> <read>: each `<commit> <branch>` of the first
# pushed over the commit the second names for it, or over none (a vid-kept/ one always: never over another), all or nothing; $W/hpe GitHub's words
hmine() { HI=$(hwho | git --git-dir="$HR" hash-object -w --stdin) && HI=$(printf '100644 blob %s\tin-charge\n' "$HI" | git --git-dir="$HR" mktree) &&
    HI=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid git --git-dir="$HR" commit-tree "$HI" -m 'ViD: who is in charge of the spec') || gref 'the file of who is in charge could not be made'; }
hpush() { _hx=$2; set -- "$1"; _hf=$1; shift; while IFS=' ' read -r _hc _hb; do case $_hb in vid-kept/*) _ho='' ;; *) _ho=$(hfnd "$_hb" "$_hx") ;; esac; set -- "$@" "--force-with-lease=refs/heads/$_hb:$_ho" "$_hc:refs/heads/$_hb"; done < "$_hf"
  gct 'git push'; git --git-dir="$HR" push -q --atomic "$HU" "$@" 2> "$W/hpe"; }
# homepush (R2): the save's first push, HEAD and refs/vid/* to the home, before the records that will name them. Nothing changed since .vid/home-at:
# no call. The branches are pushed over the commits .vid/home-at names. One found elsewhere: vid/in-charge refuses (hclaim); one that is an earlier
# commit of what is pushed, or gone, is pushed; any other is kept on a branch vid-kept/<UTC time> of the home (main's; another's with its name
# after), once the lock is renewed and the records' head is still the one read. Found elsewhere a second time: refused. One left by this folder
# itself that what is pushed does not go on from (a commit amended) is kept so too, as the saved records may still name it (hkept)
hkept() { _hz=$(date -u '+%Y-%m-%dT%H-%M-%SZ'); : > "$W/hkeep"; : > "$W/hlack"; while IFS=' ' read -r _hc _hb; do case $_hb in vid/in-charge) continue ;; esac; _hf=$(hfnd "$_hb" "$W/hexp"); [ -n "$_hf" ] && ! hanc "$_hf" "$_hc" || continue
    git --git-dir="$HR" cat-file -e "$_hf^{commit}" 2>/dev/null || echo "$_hf" >> "$W/hlack"; if [ "$_hb" = main ]; then echo "$_hf vid-kept/$_hz"; else echo "$_hf vid-kept/$_hz-$(printf %s "$_hb" | tr / -)"; fi >> "$W/hkeep"; done < "$W/hwant"; }
homepush() { _hq=$(hk | hsum); _hp=$(hwho | hsum); [ "$(hat head)" != "$HD" ] || [ "$(hat refs)" != "$_hq" ] || [ "$(hat who)" != "$_hp" ] || return 0
  hread "$HM" || gref "the spec's home $HM could not be read: $(ghwhy "$W/hve"): nothing saved"; [ "$HPR" = true ] || gref "the spec's home $HM is not a private repository: nothing saved"
  hscr; hmine; { echo "$HD main"; git for-each-ref --format='%(objectname) %(refname)' refs/vid/ | sed 's# refs/vid/# vid/#'; echo "$HI vid/in-charge"; } > "$W/hwant"
  hat at > "$W/hexp"; _hn=0; _hg=''; _hz=''; ! hatof || [ -f .vid/home-claim ] || _hg=1; hkept; [ ! -s "$W/hlack" ] || _hg=''
  while :; do
    if [ -n "$_hg" ]; then cat "$W/hwant" "$W/hkeep" > "$W/hall"; hpush "$W/hall" "$W/hexp" && break; : > "$W/netfail"; _hn=$((_hn + 1)); fi
    hfetch || gref "the spec's home $HM could not be read: $(ghwhy "$W/hfe"): nothing saved"
    awk 'FILENAME == ARGV[1] { E[$2] = $1; next } FILENAME == ARGV[2] { F[$2] = $1; next } E[$2] != F[$2] { print $1, (F[$2] == "" ? "-" : F[$2]), $2 }' "$W/hexp" "$W/hfound" "$W/hwant" > "$W/hdif"
    [ -z "$_hg" ] || [ -s "$W/hdif" ] || gref "the spec could not be pushed to its home $HM: $(ghwhy "$W/hpe"): nothing saved"
    hclaim || gref "the spec's home $HM is not as this folder left it: $HCW Nothing is saved; the next start goes on from there"
    [ "$_hn" -lt 2 ] || gref "the spec's home $HM changed again during the save: nothing saved"
    cp "$W/hfound" "$W/hexp"; hkept; cut -d' ' -f2 "$W/hdif" > "$W/hnew"
    if cut -d' ' -f1 "$W/hkeep" | grep -qxFf "$W/hnew"; then sh "$0" lock-renew > "$W/hlr" 2>&1 || gref "the spec's home $HM holds commits not made by this delivery, and they are put aside only under this session's lock: $(tail -n 1 "$W/hlr" | sed 's/^ViD github: refused — //'): nothing saved"
      _hf=$(gn git ls-remote "$SU" refs/heads/vid-state/records 2>/dev/null) || gref "the saved records' head could not be read (git ls-remote): nothing saved"; [ "$(printf '%s' "$_hf" | cut -f1)" = "$T0" ] || gref "another folder saved meanwhile: nothing is saved over its records"; HKN=1; fi
    _hg=1; done
  [ -z "$HKN" ] || ! grep -q " vid-kept/$_hz\$" "$W/hkeep" || HKL="ViD github: commits not made by this delivery were on the home's main: kept on vid-kept/$_hz"
  hatput "$HD" "$_hq" "$_hp" "$W/hwant"; rm -f .vid/home-claim; [ -f .vid/tw/home-first ] || { mkdir -p .vid/tw && echo "$HM at=$(now)" > .vid/tw/home-first; } || gref '.vid/tw/home-first could not be written'; }
# hrest (R3): the project brought to the commit the records in $W/rt name (home.head), and refs/vid/* set as it lists them, from the home; from the
# records' packed copy, one an older ViD saved, when the home lacks one of them (HPK). What only this folder holds is kept on a branch vid-kept/<UTC
# time> here (HKN, their names). hrat, once the records are in: .vid/home-at, a branch found on the home named only when what the records name goes on from it
hkeepl() { _hz=${_hz:-$(date -u '+%Y-%m-%dT%H-%M-%SZ')}; git branch "vid-kept/$_hz${2:-}" "$1" 2> "$W/hge" || gref "this folder's own commits could not be kept: $(ghwhy "$W/hge"): nothing restored"; HKN="$HKN${HKN:+, }vid-kept/$_hz${2:-}"; }
hrest() { [ -n "$EX" ] || [ -z "$(ls -A)" ] || gref 'state-restore <repo> takes an empty folder'; HPK=''; _hz=''
  RH=$(sed -n 1p "$W/rt/home.head" 2>/dev/null); [ -n "$RH" ] || gref "the records in $ST name no commit of the project: nothing restored"; sed 1d "$W/rt/home.head" > "$W/hrl"
  hread "$HM" || { ! grep -qi 'could not resolve to a repository\|HTTP 404' "$W/hve" || gref "you can open the records in $ST but not the spec's home $HM: its owner lets you in on GitHub"; gref "the spec's home $HM could not be read: $(ghwhy "$W/hve"): nothing restored"; }
  [ "$HPR" = true ] || gref "the spec's home $HM is not a private repository: nothing restored"
  hscr; hfetch || gref "the spec's home $HM could not be read: $(ghwhy "$W/hfe"): nothing restored"
  { echo "$RH"; cut -d' ' -f1 "$W/hrl"; } | sort -u > "$W/hrc"; _hm=''; while read -r _hc; do [ -n "$(git --git-dir="$HR" for-each-ref --count=1 --contains "$_hc" refs/home/ 2>/dev/null)" ] || { _hm=$_hc; break; }; done < "$W/hrc"
  if [ -n "$_hm" ]; then HPK=1; [ -s "$W/rt/home.bundle" ] || gref "the spec's home $HM does not hold the commit $_hm, which the records in $ST name: nothing restored"
    gn git --git-dir="$HR" fetch -q --no-tags "$W/rt/home.bundle" '+refs/*:refs/packed/*' '+HEAD:refs/packed-head' 2> "$W/hge" || gref "the records' packed copy of the project could not be read: $(ghwhy "$W/hge")"
    _hm=$(git --git-dir="$HR" cat-file --batch-check='%(objecttype)' < "$W/hrc" | grep -vx commit | head -n 1); [ -z "$_hm" ] || gref "neither the spec's home $HM nor the records hold a commit the records name (${_hm%% *}): nothing restored"; fi
  while read -r _hc; do echo "create refs/take/$_hc $_hc"; done < "$W/hrc" | git --git-dir="$HR" update-ref --stdin || gref 'the project could not be read from its home'
  if [ -z "$EX" ]; then git init -q . && git config core.longpaths true || gref 'the project could not be made here'; fi
  gn git fetch -q --no-tags "$HR" '+refs/take/*:refs/vid-take/*' 2> "$W/hge" || gref "the project could not be read from its home: $(ghwhy "$W/hge")"
  if [ -z "$EX" ]; then git -c core.longpaths=true checkout -q -B main "$RH" 2> "$W/hge" || gref "the project could not be laid out: $(ghwhy "$W/hge")"
  else _hl=$(git rev-parse HEAD); if git merge-base --is-ancestor "$_hl" "$RH"; then git -c core.longpaths=true merge -q --ff-only "$RH" || gref 'the project is not behind the saved one'
    else [ -z "$(git status --porcelain --untracked-files=no)" ] || gref 'the project is not behind the saved one, and holds changes not committed: commit them, and the next start keeps them on a branch'
      hkeepl "$_hl"; _hb=$(git symbolic-ref -q --short HEAD) || _hb=''; if [ -n "$_hb" ]; then set -- -B "$_hb"; else set -- --detach; fi
      git -c core.longpaths=true checkout -q "$@" "$RH" 2> "$W/hge" || { git branch -q -D "$HKN"; gref "the project could not be brought to the saved one: $(ghwhy "$W/hge"): nothing restored"; }; fi; fi
  git for-each-ref --format='%(objectname) %(refname)' refs/vid/ > "$W/hrh"; while IFS=' ' read -r _hc _hb; do _hn=$(hfnd "$_hb" "$W/hrl"); [ "$_hn" != "$_hc" ] || continue
    [ -n "$_hn" ] && git merge-base --is-ancestor "$_hc" "$_hn" 2>/dev/null || hkeepl "$_hc" "-$(printf %s "${_hb#refs/}" | tr / -)"; [ -n "$_hn" ] || git update-ref -d "$_hb"; done < "$W/hrh"
  { sed 's/^\([^ ]*\) \(.*\)$/update \2 \1/' "$W/hrl"; git for-each-ref --format='delete %(refname)' refs/vid-take/; } | git update-ref --stdin || gref 'the refs under refs/vid could not be restored'; }
hrat() { { echo "$RH main"; sed 's# refs/vid/# vid/#' "$W/hrl"; } > "$W/hwant"; : > "$W/hats"; while IFS=' ' read -r _hc _hb; do _hf=$(hfnd "$_hb"); [ -z "$_hf" ] || ! hanc "$_hf" "$_hc" || echo "$_hf $_hb" >> "$W/hats"; done < "$W/hwant"
  _hp=-; _hf=$(hfnd vid/in-charge); if [ -n "$_hf" ] && git --git-dir="$HR" show "$_hf:in-charge" > "$W/hc" 2>/dev/null; then hwho > "$W/hw"; cmp -s "$W/hw" "$W/hc" && { _hp=$(hsum < "$W/hc"); echo "$_hf vid/in-charge" >> "$W/hats"; rm -f .vid/home-claim; } || :; fi
  if [ -n "$HPK" ]; then hatput - - "$_hp" "$W/hats"; else hatput "$RH" "$(hsum < "$W/rt/home.head")" "$_hp" "$W/hats"; fi; }
tw() {
  [ -f .vid/RUN-STATE.md ] || gref "the ticket writer's subcommands run in ViD's repository (no .vid/RUN-STATE.md here)"
  REPO=$(twkey repo); [ -n "$REPO" ] || gref ".vid/tw/settings names no repo: <owner>/<name>"
  SPEC=$(twkey spec-repo); PFX=$(twkey labels-prefix); auth
}
# FB-5 C2: ghme, the login gh's own `auth status` names (kept by auth), the active account's, with several; nothing when it names none.
# pubprs, the open pull requests ($W/o) whose reviews the read takes, one number a line: each a `spec-published` line of .vid/tw/log names
# and none replaced (both modes; the line read up to the owner's words), and in GitHub manual each of that login's (in GitHub auto the dev side
# may share the account). pubrev <n>: PBQ's lines in, the read's publish lines out (round-read)
ghme() { awk '/Logged in to / { l = ""; for (i = 1; i < NF; i++) if ($i == "account" || $i == "as") { l = $(i + 1); break } if (f == "") f = l } /Active account: true/ { print l; d = 1; exit } END { if (!d) print f }' "${AUTHF:-$W/auth}" 2>/dev/null; }
# SPEC-ON-GITHUB R7: vlkeep <login>: kept as this repository's vid.login, whose name the commit-msg hook writes under a yes; 1 for what is
# no login, nothing kept
vlkeep() { case ${1%"[bot]"} in ''|[!A-Za-z0-9]*|*[!A-Za-z0-9_-]*) return 1 ;; esac; git config vid.login "$1" 2>/dev/null || :; }
# SPEC-ON-GITHUB R6: who is in charge of the spec. ICF, the record, a line each time, `in-charge <login> since=<UTC time> by=<login>
# words="<their words, or ->"`, never changed, the newest the one that counts; .vid/home-claim, the file `in-charge` as found on the spec's
# home (the same lines less the words, then `state-repo: <name>`). ickey <file>: its lines less the words; iclast <file>: `<login> <since>`
# of the newest, or nothing. icopen: the claim holds a line the record does not ($W/icn, those lines): it is not settled. icput: the lines
# of stdin put after the record's own
ICF=.vid/tw/in-charge
ickey() { sed -n 's/ words=".*//; /^in-charge /p' "$1" 2>/dev/null || :; }
iclast() { ickey "$1" | awk '{ l = $2 " " substr($3, 7) } END { if (l != "") print l }'; }
icopen() { ickey "$ICF" > "$W/icr"; ickey .vid/home-claim | awk -v R="$W/icr" 'BEGIN { while ((getline l < R) > 0) S[l] = 1 } !($0 in S)' > "$W/icn"; [ -s "$W/icn" ]; }
icput() { { cat "$ICF" 2>/dev/null || :; cat; } > "$W/icw" && mkdir -p .vid/tw && put "$ICF" < "$W/icw" || gref "$ICF could not be written"; }
icwords() { printf '%s' "$1" | tr '\t\n\r' '   ' | tr '"' "'"; }
pubprs() { awk -F'\t' -v L=.vid/tw/log -v MN="$(! manual || echo 1)" -v ME="$ME" 'BEGIN { while ((getline l < L) > 0) { p = index(l, " words=\""); if (p) l = substr(l, 1, p - 1); if (l !~ /^spec-(published|replaced) pr=[0-9]+ /) continue
    v = l; sub(/^[^=]*=/, "", v); sub(/ .*/, "", v); if (l ~ /^spec-replaced/) delete P[v]; else P[v] = 1 } }
  ($1 in P) || (MN && ME != "" && tolower($10) == tolower(ME)) { print $1 }' "$W/o"; }
pubrev() { awk -F'\t' -v OFS='\t' -v n="$1" -v me="$ME" '
  function mine(w) { w = tolower(w); return w != "" && w != "-" && (w == tolower(a) || me != "" && w == tolower(me)) }
  $1 == "a" { a = $2 } $1 == "c" && ($2 "") > (cp "") { cp = $2 } $1 == "r" || $1 == "m" { L[++k] = $0 }
  END { s = cp
    for (i = 1; i <= k; i++) { split(L[i], x, "\t"); M[i] = (x[1] == "m" && x[3] == "true" || mine(x[2])); A[i] = (x[1] == "m" || x[3] == "COMMENTED")
      if (A[i] && M[i] && (x[4] "") > (s "")) s = x[4]
      if (x[1] == "r" && x[3] ~ /^(APPROVED|CHANGES_REQUESTED|DISMISSED)$/ && (x[4] "") >= (T[x[2]] "")) { T[x[2]] = x[4]; S[x[2]] = x[3] } }
    print 0, "-", "publish", n, "push", (a == "" ? "-" : a), cp
    for (w in S) if (S[w] != "DISMISSED") print 1, T[w], "publish", n, "state", w, S[w], T[w], ((T[w] "") > (s "") ? "after" : "before")
    for (i = 1; i <= k; i++) { split(L[i], x, "\t"); if (A[i] && !M[i] && (x[4] "") > (s "")) print 2, x[4], "publish", n, "said", x[2], x[4], x[5] } }' | LC_ALL=C sort -t "$(printf '\t')" -k1,1 -k2,2r | cut -f3-; }
# BL2-3 §3, §5, §6: the team's rules for ViD's posts, the record .vid/tw/post-rules (checks/post-rules.sh reads it). pron: GitHub manual
# and a record holding a rule or a form line (a record of sources alone changes no post); prrules <post> <kind>: the values of that
# kind's rules for the post and its family (issue, for ticket, spec-ticket and ask), in the record's order
pron() { manual && [ -f .vid/tw/post-rules ] && tr -d '\r' < .vid/tw/post-rules | grep -qE '^(rule|form)	'; }
prrules() { [ -f .vid/tw/post-rules ] || return 0; tr -d '\r' < .vid/tw/post-rules | awk -F'\t' -v p="$1" -v k="$2" '$1 == "rule" && $3 == k && ($2 == p || ($2 == "issue" && p ~ /^(ticket|spec-ticket|ask)$/)) { print $4 }'; }
# prfill <post> <ViD's title> <ViD's body file> [<decisions file>]: the post's form filled (post-rules.sh fill), PFT its title and $W/pf/body its body;
# with no form, ViD's own
prfill() { rm -rf "$W/pf"; mkdir "$W/pf" && printf '%s\n' "$2" > "$W/pf.t" && sh "$HERE/post-rules.sh" fill "$1" "$W/pf.t" "$3" "$W/pf" ${4:+"$4"} || gref "the form for $1 could not be filled — nothing posted"; PFT=$(sed -n 1p "$W/pf/title"); }
# prtrail <post> <issue>: each trailer rule's line of the post, {issue} that issue's number (post-rules.sh trailer), each checked against
# its team's line first: a difference refuses, nothing more posted or committed. The lines git does not read as a trailer first, a
# blank line, then those it does ($W/prty), each classed by git itself as the last paragraph of a stand-in message; one kind alone
# printed as the record holds it
prtrail() { sh "$HERE/post-rules.sh" trailer "$1" "$2" > "$W/prt" 2>&1 || gref "$(paste -sd '|' "$W/prt" | sed 's/|/; /g') — nothing posted"
  : > "$W/prtn"; : > "$W/prty"; while IFS= read -r _tl; do if [ -n "$(printf 'x\n\n%s\n' "$_tl" | git interpret-trailers --parse 2>/dev/null)" ]; then printf '%s\n' "$_tl" >> "$W/prty"; else printf '%s\n' "$_tl" >> "$W/prtn"; fi; done < "$W/prt"
  if [ -s "$W/prtn" ] && [ -s "$W/prty" ]; then cat "$W/prtn"; printf '\n'; cat "$W/prty"; else cat "$W/prt"; fi; }
# prfirst <issue> <body file> (SP-F70): the pull request's body printed with the first-line rule's line first, {issue} that issue's
# number, then a blank line; the body as it is with no such rule, or when it begins with that line already. prnum: 0 when a rule of
# the record puts the ticket's number on the pull request or its commit (a trailer, a first line)
prfirst() { sh "$HERE/post-rules.sh" first-line pr "$1" > "$W/prl" 2>&1 || gref "$(paste -sd '|' "$W/prl" | sed 's/|/; /g') — nothing posted"
  [ -s "$W/prl" ] || { cat "$2"; return; }; awk 'FILENAME == ARGV[1] { f = $0; next } !s && /^[ \t\r]*$/ { next } !s { s = 1; if ($0 != f) print f "\n" } { print } END { if (!s) print f }' "$W/prl" "$2"; }
prnum() { [ -n "$(prrules pr trailer)$(prrules pr first-line)$(prrules commit trailer)" ]; }
# trparse <text> <what>: each line the last prtrail classed a trailer ($W/prty) listed by `git interpret-trailers --parse` of <text>;
# each that is not, a line in $W/pdc naming it and the `---` line that hides it, if one is found
trparse() { git interpret-trailers --parse < "$1" > "$W/tpp" 2>/dev/null || :; _td=$(grep -m 1 -E '^---([[:space:]]|$)' "$1" || :)
  while IFS= read -r _tl; do grep -qxF "$(printf 'x\n\n%s\n' "$_tl" | git interpret-trailers --parse 2>/dev/null)" "$W/tpp" && continue
    echo "the $2 would carry the trailer line \"$_tl\" where git does not read it as a trailer${_td:+, hidden by the line \"$_td\" before it}" >> "$W/pdc"; done < "$W/prty"; }
# askhold [<step>]: the holder of an issue a run, grade or deploy ask makes, while routing (as round.sh's label pass judges it: GitHub
# auto, a routing line in .vid/tw/log, a registry), by round.sh holders_' rule for an issue not yet taken: a run of a plan step its
# step's lane's holder; any other run, a grade and an okay the stage holder; none when the lane or the stage has none. HTK its token,
# empty for none; its label made once a token, as holder-label makes it (.vid/decide/holder-labels). askheld <n>: its `holder <n>
# <token> at=<UTC>` line in .vid/decide/holders, as the label pass writes it. round.sh keeps its own copy of the rule
askhold() { HTK=''; ! manual && grep -q '^routing ' .vid/tw/log 2>/dev/null || return 0; devagents > "$W/hda"; [ -s "$W/hda" ] || return 0
  if [ -n "${1:-}" ] && plan_block | awk -v s="$1" '/^step[ \t]/ { x = $2; sub(/[|].*/, "", x); if (x == s) f = 1 } END { exit !f }'; then _hl=$(steplane "$1")
    HTK=$(awk -F'\t' -v l="$_hl" '{ n = split($3, a, " "); for (i = 1; i <= n; i++) if (a[i] == l && l != "-") { print $2; exit } }' "$W/hda")
  else HTK=$(awk -F'\t' '$4 == 1 { print $2; exit }' "$W/hda"); fi
  [ "$HTK" != - ] || HTK=''; [ -n "$HTK" ] || return 0; mkdir -p .vid/decide; touch .vid/decide/holder-labels
  holdlab; }
# holdlab: HTK's holder label made once a token, as holder-label makes it
holdlab() { grep -qxF "$HTK" .vid/decide/holder-labels || { ghc label create "${PFX}dev-$HTK" -R "$REPO" --force --description 'ViD: the DevAgent that holds it' > /dev/null || gref "the label ${PFX}dev-$HTK could not be made"; echo "$HTK" >> .vid/decide/holder-labels; }; }
# tknum <key>: the number of the ticket published from the task file <key>, or nothing. tkholder [<issue>]: who holds that issue, for a task that
# serves it: lib.sh HOLDF in the round's read, else its line in .vid/decide/holders; a DevAgent of the registry, else -
tknum() { awk -v k="key=$1" '$1 == "published" && $3 == "kind=task" && $4 == k { n = $2 } END { if (n != "") print n }' .vid/tw/log 2> /dev/null; }
tkholder() { devagents | cut -f2 > "$W/hdt"; { [ -s "$W/hdt" ] && [ -n "${1:-}" ]; } || { echo -; return 0; }
  { awk -F'\t' -v n="$1" -v PX="$PFX" "$HOLDF"' FILENAME == ARGV[1] { NM[$1] = 1; next } $1 == "issue" && $2 == n { t = hold($4, $3, PX, NM); if (t != "") print t; exit }' "$W/hdt" .vid/round/read 2> /dev/null
    awk -v n="$1" '$1 == "holder" && $2 == n { t = $3 } END { if (t != "") print t }' .vid/decide/holders 2> /dev/null; } | grep -xF -f "$W/hdt" | head -n 1 | grep . || echo -; }
askheld() { [ -z "$HTK" ] || echo "holder $1 $HTK at=$(stamp)" >> .vid/decide/holders; }
# prparent <post> <n> [<the parent linked already>] (BL2-3 §6): after issue n is made, with pron, the sub-issue of the parent rule of its post or
# family (the first), unless linked already; then for each parent-list rule its line `- [ ] #<n>` added to that section of the parent's body,
# the body read and written back whole (never checked: the team's text), `listed <n> parent=<p>` logged. What GitHub refuses, or a heading
# not found: the issue stands, one line on stderr, `unlisted <n> parent=<p> why="<…>"` logged for a list, nothing retried
prparent() { pron || return 0; _pp=$(prrules "$1" parent | head -n 1); [ -n "$_pp" ] || return 0
  if [ "${3:-}" != "$_pp" ]; then { _pi=$(ghc api "repos/$REPO/issues/$2" --jq .id 2> "$W/ppe") && [ -n "$_pi" ] && PARENTPOST=yes ghc api -X POST "repos/$REPO/issues/$_pp/sub_issues" -F "sub_issue_id=$_pi" > /dev/null 2> "$W/ppe"; } ||
      echo "ViD github: #$2 is not a sub-issue of #$_pp: $(ghwhy "$W/ppe" | grep . || echo 'GitHub did not make the link')" >&2; fi
  for _pw in $(prrules "$1" parent-list); do _pr=''
    if ! ghc issue view "$_pp" -R "$REPO" --json body --jq .body > "$W/ppb" 2> "$W/ppe"; then _pr="its body could not be read ($(ghwhy "$W/ppe"))"
    else _rc=0; sh "$HERE/post-rules.sh" list "$W/ppb" "$_pw" "$2" > "$W/ppn" 2>/dev/null || _rc=$?
      case $_rc in 0) if ghc issue edit "$_pp" -R "$REPO" --body-file "$W/ppn" > /dev/null 2> "$W/ppe"; then twlog "listed $2 parent=$_pp at=$(now)"; continue; fi; _pr="GitHub refused the edit ($(ghwhy "$W/ppe"))" ;;
        3) continue ;; *) _pr='no such heading in its body' ;; esac; fi
    echo "ViD github: #$2 is not listed in #$_pp's \"$_pw\": $_pr" >&2; twlog "unlisted $2 parent=$_pp why=\"$(printf '%s' "$_pr" | tr '\t\n\r"' "   '")\" at=$(now)"; done
  rm -f "$W/gfail"; }
# codemain (v0.26.10.28.2, R3): the code repository's main as git ls-remote reads it, its commit; `none` when the read succeeds and lists no head at all, an empty
# repository; `absent` when it lists heads but no main; a failed read returns 1 and says nothing. codemain <its address> reads that address, no gh call
codemain() { _u=${1:-}; [ -n "$_u" ] || { _u=$(rurl "$REPO" 2>/dev/null) && [ -n "$_u" ]; } || return 1; gn git ls-remote "$_u" > "$W/lsr" 2>/dev/null || return 1
  _m=$(awk '$2 == "refs/heads/main" { print $1; exit }' "$W/lsr"); if [ -n "$_m" ]; then echo "$_m"; elif grep -q 'refs/heads/' "$W/lsr"; then echo absent; else echo none; fi; }
# exptree [say]: TR, the tree of exactly R2's paths at ViD's HEAD (H), built in a temporary index — never ViD's own;
# $W/xp the paths it holds. A path not at HEAD is left out (named, with say); an ignored file is refused
# GM-4 F8: H is the commit the team has, lib.sh's applied, in every mode: HEAD, and in GitHub manual the applied commit (GM-2 T1,
# .vid/tw/applied), so the team gets the applied version: every path, and TEST-DIFFERENCES.md cut from its INVENTORY.md (FP-P1 F-43: and
# INVENTORY.md and STAGES.md themselves, whole, in every mode, so the team's folder holds the whole test list). The issue form
# issue-form: names is no part of it, in any mode: ViD alone reads it, at HEAD. FP-P1 F-45: in GitHub manual, TEAM-PLAN.md, the link to
# the plan by team on the code repository's branch vid-plan (repo:'s)
exptree() {
  _xc=$(applied); XW=HEAD; ! manual || XW='the applied commit'
  if manual; then [ -n "$_xc" ] && git cat-file -e "$_xc^{commit}" 2>/dev/null || gref "GitHub manual: .vid/tw/applied names no commit of this repository${_xc:+ ($_xc)}; /vid mode manual records the applied version the team has"; fi
  H=$(git rev-parse -q --verify "$_xc^{commit}") && [ -n "$_xc" ] || gref "no commit at $XW"
  GIT_INDEX_FILE="$W/index"; export GIT_INDEX_FILE; git read-tree --empty || gref 'the temporary index could not be made'
  : > "$W/xp"
  for p in $(printf '%s\n' "$EXPORTP" | tr ' ' '\n'); do   # BL-B1 R5.1: lib.sh's one list, a path a line (this file's IFS is a newline)
    q=${p%/}; git ls-tree -r -z --name-only "$H" -- "$q" > "$W/xf"
    if [ ! -s "$W/xf" ]; then [ -n "${1:-}" ] && echo "ViD github: $p is not at $XW — not exported"; continue; fi
    git check-ignore -z --stdin --no-index < "$W/xf" > "$W/xi" 2>/dev/null || true
    [ ! -s "$W/xi" ] || gref "$p holds a file git ignores ($(tr '\0' '\n' < "$W/xi" | head -n 1)) — an ignored file is never exported"
    git ls-tree -r -z "$H" -- "$q" | git update-index -z --index-info || gref "$p could not be read at $XW"
    printf '%s\n' "$p" >> "$W/xp"
  done
  git show "$H:INVENTORY.md" 2>/dev/null | awk '/^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } b && /^[ \t]*difference[ \t]*[|]/' > "$W/dif"
  if [ -s "$W/dif" ]; then { printf '# The test differences: INVENTORY.md'"'"'s difference rows, verbatim\n\n'; cat "$W/dif"; } | git hash-object -w --stdin > "$W/difb" &&
    git update-index --add --cacheinfo "100644,$(cat "$W/difb"),TEST-DIFFERENCES.md" || gref 'TEST-DIFFERENCES.md could not be made'; echo TEST-DIFFERENCES.md >> "$W/xp"
  elif [ -n "${1:-}" ]; then echo "ViD github: INVENTORY.md at $XW has no difference row — TEST-DIFFERENCES.md not exported"; fi
  # FP-P1 F-45 (§14 design 6): in GitHub manual, TEAM-PLAN.md, the link to the plan by team on the code repository's branch vid-plan;
  # its words change only with repo:
  if manual; then _xr=$(twkey repo); [ -n "$_xr" ] || gref ".vid/tw/settings names no repo: <owner>/<name> — TEAM-PLAN.md names its link"
    printf '# The plan by team\n\nViD keeps the plan by team current on the branch vid-plan of this repository, rewritten at the owner'"'"'s calls: https://github.com/%s/blob/vid-plan/TEAM-PLAN.md\n\nWhere the link opens nothing yet, the plan appears there after ViD'"'"'s next call.\n' "$_xr" | git hash-object -w --stdin > "$W/tpb" &&
      git update-index --add --cacheinfo "100644,$(cat "$W/tpb"),TEAM-PLAN.md" || gref 'TEAM-PLAN.md could not be made'; echo TEAM-PLAN.md >> "$W/xp"; fi
  [ -s "$W/xp" ] || gref "nothing to export: none of R2's paths is at $XW"
  # 0.26.11.1.2 (R7): in the exported copy alone, each text file's profane words (lib.sh's PROF, the writer's list) written "(a word)";
  # a binary file, a file with none, and ViD's own files are left as they are, and nothing is refused
  # git's raw names, NUL-separated (-z) both ways; a newline in a name read as \001 between the two, and given back
  git ls-files -s -z > "$W/xl0" || gref 'the export index could not be read'; _x1=$(printf '\001')
  # a raw name holding \001 itself is refused, named (the carrier would turn it into a newline); each record read whole, split at its first tab
  _xa=$(tr '\000' '\n' < "$W/xl0" | grep -F "$_x1" | head -n 1) || true; [ -z "$_xa" ] || gref "a file name holds a \\001 byte, which the export cannot carry: ${_xa#*	}"
  tr '\n\000' '\001\n' < "$W/xl0" > "$W/xl"; : > "$W/xu"; _xf=''
  while IFS= read -r _xr; do _xm=${_xr%%	*}; _xp=${_xr#*	}; case ${_xm%% *} in 100*) ;; *) continue ;; esac; _xb=${_xm#* }; _xb=${_xb%% *}
    git cat-file blob "$_xb" > "$W/xb" || { _xf=$_xp; break; }; grep -Iq . "$W/xb" || continue   # a binary file as it is
    awk "$PROF"' prof($0) != "" { f = 1; exit } END { exit !f }' "$W/xb" || continue
    { awk "$PROF"' { print profx($0) }' "$W/xb" > "$W/xc" && { [ -z "$(tail -c 1 "$W/xb")" ] || { printf '%s' "$(cat "$W/xc")" > "$W/xd" && mv -f "$W/xd" "$W/xc"; }; } &&   # no final newline added
      _xn=$(git hash-object -w "$W/xc") && { printf '%s %s\t' "${_xm%% *}" "$_xn"; printf '%s' "$_xp" | tr '\001' '\n'; printf '\000'; } >> "$W/xu"; } || { _xf=$_xp; break; }
  done < "$W/xl"; [ -z "$_xf" ] || gref "a profane word in $_xf could not be blanked in the export"
  [ ! -s "$W/xu" ] || git update-index -z --index-info < "$W/xu" || gref 'the blanked copies could not be put in the export'
  TR=$(git write-tree) || gref 'the export tree could not be written'; unset GIT_INDEX_FILE; }
# stpriv <repo>: ST and SU, its URL, or a refusal unless it is private (R6). sturl: the same for stloc's repository
# Call-cost part 4 (K8): a repository's address, visibility and permission read once a call and kept in the call's folder (lib.sh vcf).
# rkept <owner/name> <2 url | 3 private | 4 permission>…: the kept ones, a tab apart, printed, else exit 1 (any not kept). rkeep
# <owner/name> <url> <private> <permission>: kept, a dash for one not read: a line appended, a later line's value standing over an
# earlier one's. rurl <owner/name>: its address, kept or read by one gh repo view (exit 1, nothing printed, when it fails). Read and
# written by the shell alone, no program started
rkept() { [ -n "$VCF" ] && [ -f "$VCF/repos" ] || return 1; _kn=$1; shift; _k2=''; _k3=''; _k4=''
  while IFS="$(printf '\t')" read -r _ka _kb _kc _kd; do [ "$_ka" = "$_kn" ] || continue
    [ "$_kb" = - ] || _k2=$_kb; [ "$_kc" = - ] || _k3=$_kc; [ "$_kd" = - ] || _k4=$_kd; done < "$VCF/repos"
  _ko=''; for _kx; do eval "_kv=\$_k$_kx"; [ -n "$_kv" ] || return 1; _ko="$_ko${_ko:+$(printf '\t')}$_kv"; done; printf '%s\n' "$_ko"; }
rkeep() { [ -n "$VCF" ] && [ -n "$1" ] || return 0; printf '%s\t%s\t%s\t%s\n' "$1" "${2:--}" "${3:--}" "${4:--}" >> "$VCF/repos" 2>/dev/null || :; }
# rlook <owner/name>: rurl, its failure told apart: exit 3, GitHub says there is no such repository; 1, it could not be read
rlook() { rurl "$1" 2> "$W/lke" && return 0; ! grep -qi 'could not resolve to a repository\|HTTP 404' "$W/lke" || return 3; return 1; }
rurl() { rkept "$1" 2 && return 0; _ru=$(ghc repo view "$1" --json url --jq .url) && [ -n "$_ru" ] || return 1; rkeep "$1" "$_ru" - -; printf '%s\n' "$_ru"; }
# rurlp <owner/name>: rurl, and in a call's folder its visibility read by the same one gh repo view and kept with it (call-cost part 8:
# the lock's, so a round's first save, after its first renewal, reads no address, stpriv taking both from the folder); outside one, rurl
rurlp() { [ -n "$VCF" ] || { rurl "$1"; return $?; }; rkept "$1" 2 && return 0
  _sv=$(ghc repo view "$1" --json isPrivate,url --jq '"\(.isPrivate)\t\(.url)"') || return 1; _ru=''
  case $_sv in *"$(printf '\t')"*) _ru=${_sv#*"$(printf '\t')"} ;; esac; [ -n "$_ru" ] || return 1; rkeep "$1" "$_ru" "${_sv%%"$(printf '\t')"*}" -; printf '%s\n' "$_ru"; }
# emain: ST (SU its address) holds no branch yet: a main of no files pushed there first (the lock's take; RECORDS-REPO: the move's first copy). RP a repository
emain() { _e=$(git -C "$RP" hash-object -w -t tree /dev/null) && _c=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid git -C "$RP" commit-tree "$_e" -m "ViD's repository's default branch, so that ViD's lock is never it") || gref 'the default branch could not be made'
  gct 'git push'; git -C "$RP" push -q "$SU" "$_c:refs/heads/main" 2> "$W/lhe" || { gn git ls-remote --heads "$SU" 2>/dev/null | grep -q . || gref "the default branch of $ST could not be pushed: $(ghwhy "$W/lhe")"; }; }
# stpriv <owner/name>: ST it, SU its address, refused unless it is private (one gh repo view of both, or none when the call keeps them)
stpriv() { ST=$1; if _sv=$(rkept "$ST" 3 2); then _sp=${_sv%%"$(printf '\t')"*}; SU=${_sv#*"$(printf '\t')"}; else
    _sv=$(ghc repo view "$ST" --json isPrivate,url --jq '"\(.isPrivate)\t\(.url)"' 2>/dev/null) || _sv=''; _sp=${_sv%%"$(printf '\t')"*}; SU=''
    case $_sv in *"$(printf '\t')"*) SU=${_sv#*"$(printf '\t')"} ;; esac; [ "$_sp" != true ] || [ -z "$SU" ] || rkeep "$ST" "$SU" "$_sp" -; fi
  [ "$_sp" = true ] || gref "$ST is not a private repository: ViD's records never go there"; [ -n "$SU" ] || gref "no access to $ST"; }
sturl() { stloc; stpriv "$ST"; }
# vrec (call-cost part 4, K21): <git dir>/vid-records.git, a bare repository made when missing, printed: its refs/heads/records the saved
# records' head this folder last saved or restored, with its objects, kept across calls; never a ref of the project, so the project's
# bundle never carries it. vrput <repository> <commit>: that commit, from that repository, kept there (a local push, no network)
vrec() { _vgd=$(git rev-parse --absolute-git-dir 2>/dev/null) || return 1; [ -d "$_vgd/vid-records.git" ] || git init -q --bare "$_vgd/vid-records.git" > /dev/null 2>&1 || return 1; printf '%s\n' "$_vgd/vid-records.git"; }
vrput() { git -C "$1" push -q -f "$VR" "$2:refs/heads/records" > /dev/null 2>&1 || :; }
# cpost (LIVE-PANELS §4), GitHub auto alone (GMA): at the end of a save whose records were accepted or are as saved, ViD's console,
# .vid/face/console.json, on vid-state/console beside them: one commit with no parent holding console.json alone, the records' author, with a
# lease on the head the save read at its start (HL). Pushed only when that head is not the commit in .vid/console-at, or the file, read without
# its written and its board's asOf (as next-page.sh console compares it), has another checksum than the one there: `<commit> <cksum's two
# numbers>`. Over 3 MB the DevAgents' views are left out (cslim). One try, 60 seconds at most (VID_NET_CONSOLE, the self-test's shorter one). A
# failure changes nothing of the save and prints nothing: one line in .vid/console-post.failed (the wait prints it, the panel says since when), `<UTC of the first
# failure> <why>`, gone once a post goes through, and the next save tries again
cpost() { [ -n "$GMA" ] && [ -s .vid/face/console.json ] || return 0; _cf=.vid/face/console.json; _cr=refs/heads/vid-state/console; _ch=''; _ca=''
  case $HL in *"	$_cr"*) _ch=${HL%%"	$_cr"*}; _ch=${_ch##*'
'} ;; esac
  _ck=$(sed -e 's/^{"format":1,"kind":"vid","written":"[^"]*"//' -e 's/"asOf":"[^"]*"//' "$_cf" | cksum); [ ! -f .vid/console-at ] || IFS= read -r _ca < .vid/console-at || :
  [ -z "$_ch" ] || [ "$_ca" != "$_ch $_ck" ] || { [ ! -e .vid/console-post.failed ] || rm -f .vid/console-post.failed; return 0; }
  if [ "${_ck##* }" -gt 3145728 ]; then cslim < "$_cf" > "$W/cj" && _cf=$W/cj || { cfailed 'it could not be made smaller'; return 0; }; fi
  _cb=$(git -C "$RP" hash-object -w --stdin < "$_cf") && _cb=$(printf '100644 blob %s\tconsole.json\n' "$_cb" | git -C "$RP" mktree) &&
    _cb=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid git -C "$RP" commit-tree "$_cb" -m "ViD's console") || { cfailed 'it could not be committed'; return 0; }
  gct 'git push'; _cx=0; ( net_say() { :; }; NET_L=${VID_NET_CONSOLE:-60}; NET_R1=1; git -C "$RP" push -q "--force-with-lease=$_cr:$_ch" "$SU" "$_cb:$_cr" ) 2> "$W/cpe" || _cx=$?
  case $_cx in 0) printf '%s %s\n' "$_cb" "$_ck" | put .vid/console-at || :; [ ! -e .vid/console-post.failed ] || rm -f .vid/console-post.failed ;; 124) cfailed "GitHub gave no answer in ${VID_NET_CONSOLE:-60} s" ;; *) _cx=$(ghwhy "$W/cpe"); cfailed "${_cx:-git push failed}" ;; esac; }
cfailed() { _cw=$(sed -n '1s/ .*//p' .vid/console-post.failed 2>/dev/null) || :; printf '%s the console could not be posted to %s: %s\n' "${_cw:-$(now)}" "$ST" "$1" | put .vid/console-post.failed || :; }
# cslim: a console's file in, the same out with each DevAgent's view (devagents[].file) null and its why `its own view is on GitHub`. It reads
# the text between quotation marks in turn, inside a string and outside one, so a large file takes one pass
cslim() { LC_ALL=C awk 'BEGIN { RS = "\"" } { q = NR > 1 && !NQ ? "\"" : ""; NQ = 0; n = length($0) }
    S { m = 0; for (i = n; i > 0 && substr($0, i, 1) == "\\"; i--) m = !m
      LS = !C && !m ? $0 : ""; C = m; if (!SK && !SV) printf "%s%s", q, $0; if (!m) { S = 0; if (SV) { SV = 0; NQ = 1 } } next }
    { S = 1; C = 0; k = substr($0, 1, 1) == ":" ? LS : ""; if (d == 1 && k == "devagents") V = 1
      if (V && d == 3 && !SK && k == "file" && substr($0, 2, 1) == "{") { printf "%s:null", q; q = ""; SK = 1; WY = 1 }
      if (V && d == 3 && !SK && k == "why" && WY) { printf "%s:\"its own view is on GitHub\"", q; SV = 1; WY = 0; next }
      b = SK ? 0 : 1; for (i = 1; i <= n; i++) { c = substr($0, i, 1); if (c == "{" || c == "[") d++; else if (c == "}" || c == "]") { d--; if (SK && d == 3) { SK = 0; b = i + 1; q = "" } } }
      if (d < 2) V = 0; if (!SK) printf "%s%s", q, substr($0, b) }'; }
# stloc (GM-4 F2): ST, where the lock and the saved records live, one rule in every mode: state-repo:, else the spec repository, which is
# for a project saved or approved before RECORDS-REPO R1 alone: the setup of a new one names it in both modes, and GitHub manual's switch asks it (GM M15)
mvsay() { echo "the records moved to $1: run /vid:vid-run $1 in an empty folder. This folder is left as it is; anything in it that was never saved is here alone"; }
# mvat <url> <git ls-remote lines>: where a place's lock says its records moved to (RECORDS-REPO §3.3), or nothing; exit 1 when its lock cannot be read
mvat() { awk '$2 == "refs/heads/vid-state/lock" { f = 1 } END { exit !f }' "$2" || return 0; rm -rf "$W/mva"; git init -q --bare "$W/mva"
  gn git --git-dir="$W/mva" fetch -q "$1" refs/heads/vid-state/lock 2>/dev/null || return 1; mvd "$(git --git-dir="$W/mva" show FETCH_HEAD:lock | sed -n 's/^session: //p')" || :; }
# oldrec <spec repository> (RECORDS-REPO §2): OLDR, what of this project's records the old place holds, its branches' names, or nothing: none of
# them, or no such repository yet; OLDM, where its lock says they moved. Unread is a refusal
oldrec() { OLDR=''; OLDM=''; [ -n "$1" ] || return 0; _orc=0; _or=$(rlook "$1") || _orc=$?; [ "$_orc" != 3 ] || return 0; [ "$_orc" = 0 ] || gref "whether $1 holds this project's records could not be read"
  gn git ls-remote "$_or" refs/heads/vid-state/records refs/heads/vid-state/lock > "$W/old" 2>/dev/null && OLDM=$(mvat "$_or" "$W/old") || gref "whether $1 holds this project's records could not be read"; OLDR=$(cut -f2 "$W/old" | paste -sd ' ' -); }
stloc() { ST=$(twkey state-repo); [ -n "$ST" ] || ST=$SPEC; }
# 0.26.10.29.2 (R3, R11): oprs <n>, the open pull requests naming ticket n (the body's first line `ticket: #<n>`), one a line, from the
# list of open pull requests, as the round's read takes it (no search, which GitHub indexes late), read whole: a list as long as
# the limit (VID_OPRS_LIMIT, 1000) is a refusal, never a short list
oprs() { _lm=${VID_OPRS_LIMIT:-1000}; ghc pr list -R "$REPO" --state open --limit "$_lm" --json number,headRefName,isDraft,headRefOid,labels,body,comments,updatedAt,author --jq "$RPQ" > "$W/op" || gref "the open pull requests naming #$1 could not be read — nothing posted"
  [ "$(grep -c . "$W/op")" -lt "$_lm" ] || gref "the open pull requests could not be read whole ($_lm or more), so those naming #$1 are not known — nothing posted"
  awk -F'\t' -v n="$1" '{ t = $6; if (t !~ /^ticket: #/) next; sub(/^ticket: #/, "", t); sub(/[^0-9].*$/, "", t); if (t == n) print $1 }' "$W/op"; }
# rhd: the saved records' head (empty while none is saved); a failed read is a refusal, never "none"
rhd() { _o=$(gn git ls-remote "$SU" refs/heads/vid-state/records 2>/dev/null) || gref "the saved records' head could not be read (git ls-remote) — nothing posted"; printf '%s' "$_o" | cut -f1; }
# 0.26.10.29.2 (R12): rhead, outside the round (which marks its calls VID_CALLER=round, GM-4 F2: the one mark; /vid next's calls and every
# direct call are checked alike, and pass while the lock is this session's, as vid-connect's start leaves it), a post, amendment, withdrawal or telling refuses
# while another live session holds the run's lock, and while .vid/state-at is not the saved records' head (with no state-at: only while
# none is saved), so a folder behind them never sends a row twice and nothing goes out unrecorded beside a run
rhead() { [ "${VID_CALLER:-}" != round ] || return 0
   sturl; _h=$(rhd) || exit 1
  _ll=$(gn git ls-remote "$SU" refs/heads/vid-state/lock 2>/dev/null) || gref 'the lock could not be read — nothing posted'
  if [ -n "$(printf '%s' "$_ll" | cut -f1)" ]; then rm -rf "$W/rl"; git init -q "$W/rl" && gn git -C "$W/rl" fetch -q "$SU" refs/heads/vid-state/lock && _lb=$(git -C "$W/rl" show FETCH_HEAD:lock) || gref 'the lock could not be read — nothing posted'
    _ls=$(printf '%s\n' "$_lb" | sed -n 's/^session: //p'); _la=$(printf '%s\n' "$_lb" | sed -n 's/^at: //p'); _ag=$(($(date +%s) - ${_la:-0})); _me=${CLAUDE_CODE_SESSION_ID:-$(cat .vid/lock-session 2>/dev/null)}
    ! _mn=$(mvd "$_ls") || gref "$(mvsay "$_mn") — nothing posted"   # RECORDS-REPO §3.3
    [ "$_ls" = "$_me" ] || [ "$_ag" -ge "${VID_LOCK_COLD:-900}" ] || gref "the run's lock is held by $_ls, ${_ag}s old: this goes out through that run, or by sh checks/github.sh tw-hand once the lock is free — nothing posted"; fi
  if [ -f .vid/state-at ]; then [ "$_h" = "$(cat .vid/state-at)" ] || gref "this folder's records are not the saved records' head (${_h:-none}): another folder saved since. sh checks/github.sh tw-hand restores them first — nothing posted"
  else [ -z "$_h" ] || gref "this folder holds no saved state while records are saved ($(printf %.12s "$_h")): sh checks/github.sh tw-hand restores them first — nothing posted"; fi; }
# hov <n> <rows> (0.26.10.29.2, R3): the log already holds ticket n's handover of these rows since its newest writing
hov() { awk -v n="$1" -v r="rows=$2" '($1 == "published" || $1 == "amended") && $2 == n { f = 0 } $1 == "handover" && $2 == n { for (i = 3; i <= NF; i++) if ($i == r) f = 1 } END { exit !f }' .vid/tw/log 2>/dev/null; }
# tell <n> <file>: the comment on issue n and on each of its open pull requests (0.26.10.29.2, R3, R11), whoever claimed it or not; OP
# their numbers. The pull requests are read first ($W/opn, unless the caller read them already), so a failed read posts nothing
tell() { [ -f "$W/opn" ] || oprs "$1" > "$W/opn"; OP=$(paste -sd , "$W/opn"); ghc issue comment "$1" -R "$REPO" --body-file "$2" > /dev/null || return 1; for _p in $(cat "$W/opn"); do ghc pr comment "$_p" -R "$REPO" --body-file "$2" > /dev/null || return 1; done; }
# xlocal (FB-3 B2): with one repository in GitHub manual ViD's line of export commits is refs/vid/export (XR) of its own repository, and
# .vid/spec.git a copy made from it: the predicate that decides where a ticket quotes the spec (writer.sh reading, tw-hand)
xlocal() { [ "$(twkey layout)" = one ] && manual; }
# wasmanual (FB-3 B2): the project has ever been in GitHub manual, by the owner's recorded answers
wasmanual() { grep -q '^setup-answered key=github-mode value="manual"' .vid/plan/setup 2>/dev/null; }
XR=refs/vid/export; XFETCH=''
# xfollow: refs/vid/export moved to .vid/spec.git's main, forward only (the relative path, so Git Bash needs no translation); 1 when it is none
xfollow() { _xo=$(git rev-parse -q --verify "$XR^{commit}" 2>/dev/null || true); _xn=$(git --git-dir="$SG" rev-parse -q --verify refs/heads/main) || return 1; [ "$_xo" != "$_xn" ] || return 0
  [ -z "$_xo" ] || git --git-dir="$SG" merge-base --is-ancestor "$_xo" "$_xn" 2>/dev/null || return 1; gn git fetch -q --no-tags .vid/spec.git "refs/heads/main:$XR" 2>/dev/null && [ "$(git rev-parse -q --verify "$XR^{commit}")" = "$_xn" ]; }
# specloc (FB-3 B2, xlocal's specgit): SM the newest export, refs/vid/export, and .vid/spec.git's main set from it. A project whose exports
# were pushed moves them in once, while the ref lacks the log's newest export: from .vid/spec.git's main when that holds it, else from
# the spec repository its spec-repo: still names, fetched this once; from neither, refused (no export a ticket names is lost)
specloc() { SURL=''; _xe=$(awk '$1 == "export" { v = $2 } END { print v }' .vid/tw/log 2>/dev/null); _xm=''
  if git rev-parse -q --verify "$XR^{commit}" > /dev/null 2>&1; then [ -z "$_xe" ] || git merge-base --is-ancestor "$_xe" "$XR" 2>/dev/null || _xm=1; elif [ -n "$_xe$XFETCH" ]; then _xm=1; fi
  if [ -n "$_xm" ]; then
    [ -n "$_xe" ] && git --git-dir="$SG" merge-base --is-ancestor "$_xe" refs/heads/main 2>/dev/null || { [ -z "$SPEC" ] || specmain; }
    if [ -n "$_xe" ]; then git --git-dir="$SG" merge-base --is-ancestor "$_xe" refs/heads/main 2>/dev/null && { xfollow || xjoin; } || gref "the export $(printf %.12s "$_xe"), the newest .vid/tw/log names, is in neither this project ($XR, .vid/spec.git) nor ${SPEC:-a spec repository}: name the spec repository that holds it once (sh checks/planner.sh setup spec-repo <owner/name> --words \"<their words>\"), and the exports are moved into the project"
    elif git --git-dir="$SG" rev-parse -q --verify refs/heads/main > /dev/null; then xfollow || gref "the exports could not be moved into the project ($XR)"; fi; fi
  SM=$(git rev-parse -q --verify "$XR^{commit}" 2>/dev/null || true)
  if [ -n "$SM" ]; then git --git-dir="$SG" update-ref refs/heads/main "$SM" || gref "$SG could not be set from $XR"; else git --git-dir="$SG" update-ref -d refs/heads/main 2>/dev/null || true; fi; }
# xjoin: a line pushed elsewhere since (another spec repository, or its main put back) and the one the ref kept, joined by one commit of the
# pushed one's tree, the pushed one first, so no export of either is lost; logged as an export kept in the project
xjoin() { _jn=$(git --git-dir="$SG" rev-parse refs/heads/main) && _jf=$(kv "$(awk '$1 == "export" { l = $0 } END { print l }' .vid/tw/log)" from) && [ -n "$_jf" ] || return 1
  _jd=$(git log -1 --format=%cI "$_jf" 2>/dev/null || true)   # the applied commit's dates, as spec-export's, so the same join is the same commit
  _jc=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid GIT_AUTHOR_DATE="$_jd" GIT_COMMITTER_DATE="$_jd" git --git-dir="$SG" commit-tree "$_jn^{tree}" -p "$_jn" -p "$_xo" -m "ViD export of $(printf %.12s "$_jf")" -m "from: $_jf") || return 1
  git --git-dir="$SG" update-ref refs/heads/main "$_jc" && xfollow && twlog "export $_jc from=$_jf state=local at=$(now)"; }
# specgit: .vid/spec.git, a bare repository whose objects borrow ViD's (alternates) — the export is built and pushed
# there; SG its path, SURL the spec repository's URL, SM its main (fetched), or empty (main 404–411)
specgit() {
  xlocal || ! wasmanual || [ -z "$SPEC" ] || [ "$(lc "$SPEC")" != "$(lc "$(twkey state-repo)")" ] || gref "spec-repo: names the state-repo:, $SPEC, ViD's own state repository: answer it again (sh checks/planner.sh setup spec-repo <owner/name> --words \"<their words>\")"   # FB-3 B2: manual's state repository may be the old spec repository
  xlocal || [ -n "$SPEC" ] || gref ".vid/tw/settings names no spec-repo: — sh checks/github.sh spec-setup first"
  SG=$(pwd -P)/.vid/spec.git
  [ -d "$SG" ] || { git init -q --bare "$SG" && git --git-dir="$SG" symbolic-ref HEAD refs/heads/main; } || gref "$SG could not be made"
  GC=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) && case $GC in /*|?:/*) ;; *) false ;; esac || { GC=$(cd "$(git rev-parse --git-common-dir)" && pwd -P); ! command -v cygpath > /dev/null 2>&1 || GC=$(cygpath -m "$GC"); }   # git before 2.31 has no --path-format; Git Bash's cygpath gives Windows git's form
  printf '%s/objects\n' "$GC" > "$W/alt" || exit 1; put "$SG/objects/info/alternates" < "$W/alt" || exit 1   # the path in the form the git that reads it gives, never the shell's (v0.26.10.25.2.1, F-007: Git Bash's /c/… is no path to Windows git)
  if xlocal; then specloc; else specmain; fi; }
specmain() {   # the spec repository's main, fetched
  SURL=$(rurl "$SPEC" 2>/dev/null) && [ -n "$SURL" ] || gref "no access to the spec repository $SPEC: gh repo view $SPEC failed (sh checks/github.sh spec-setup makes it)"
  SM=$(gn git --git-dir="$SG" ls-remote "$SURL" refs/heads/main 2>/dev/null | cut -f1)
  if [ -n "$SM" ]; then keeperr gn git --git-dir="$SG" fetch -q "$SURL" "+refs/heads/main:refs/heads/main" 2>/dev/null || gref "the spec repository $SPEC could not be fetched (git needs its credentials: gh auth setup-git)"
  else git --git-dir="$SG" update-ref -d refs/heads/main 2>/dev/null || true; fi; }

# ownp <tree> (GM-2 T1): $W/own, the export's own files, once a call: every file of the tree it builds now, and every file an
# earlier export of ViD's put on the spec repository's main, read from main's history: the files each export commit added or
# changed, an export commit being one authored ViD <vid@export.invalid> whose message opens "ViD export of ", as spec-export
# writes it (a share's push has that author too, and is no export); no record kept beside it. Any other file, one under
# design/ too, is no export's
ownp() { [ ! -f "$W/own" ] || return 0
  { git --git-dir="$SG" ls-tree -r -z --name-only "$1" && { [ -z "$SM" ] || git --git-dir="$SG" log -z --format= --name-only --no-renames --diff-filter=AMT --author='<vid@export\.invalid>' --grep='^ViD export of ' "$SM"; }; } > "$W/own0" || return 1
  tr '\n\000' '\001\n' < "$W/own0" | grep -v '^$' | sort -u > "$W/own"; }
# mtree <commit or nothing> <tree> (GM-2 T1): in .vid/spec.git, the commit's tree with every one of the export's own files (ownp)
# taken out and the tree's entries put in, printed: GitHub manual's export commit, which keeps every file of the spec repository's
# main no export put there. A commit whose own files hold the tree already gives its own tree back, so the export and the
# freshness check compare the export's own files alone
mtree() { ownp "$2" || return 1; _mi=$W/mindex; rm -f "$_mi"; GIT_INDEX_FILE=$_mi git --git-dir="$SG" read-tree --empty || return 1
  if [ -n "$1" ]; then git --git-dir="$SG" ls-tree -r -z "$1" > "$W/ml0" || return 1
    tr '\n\000' '\001\n' < "$W/ml0" | awk -v O="$W/own" 'BEGIN { while ((getline l < O) > 0) own[l] = 1 } { p = substr($0, index($0, "\t") + 1); if (!(p in own)) print }' | tr '\001\n' '\n\000' > "$W/ml1"
    [ ! -s "$W/ml1" ] || GIT_INDEX_FILE=$_mi git --git-dir="$SG" update-index -z --index-info < "$W/ml1" || return 1; fi
  git --git-dir="$SG" ls-tree -r -z "$2" > "$W/ml2" && GIT_INDEX_FILE=$_mi git --git-dir="$SG" update-index -z --index-info < "$W/ml2" || return 1
  GIT_INDEX_FILE=$_mi git --git-dir="$SG" write-tree; }

# 0.26.10.28.7 (R6): the share's helpers. lform: a name in GitHub's login form (letters, digits, single hyphens, 1 to 39)
lform() { case "${1:-}" in ''|-*|*-|*--*|*[!A-Za-z0-9-]*) return 1 ;; esac; [ ${#1} -le 39 ]; }
srepo() { SREPO=${1:-}; case "$SREPO" in */*/*) gref "'$SREPO' is not <owner>/<name>" ;; */*) ;; *) gref "'$SREPO' is not <owner>/<name>" ;; esac
  lform "${SREPO%%/*}" || gref "'${SREPO%%/*}' is not a GitHub account name"; case "${SREPO#*/}" in ''|.|..|*[!A-Za-z0-9._-]*) gref "'${SREPO#*/}' is not a repository name" ;; esac; SOWN=${SREPO%%/*}; }
slogin() { auth; SHARE=yes; LOGIN=$(ghc api user --jq .login 2>/dev/null) && lform "$LOGIN" || gref 'your GitHub login could not be read'; }
# lc: lower case, as GitHub compares logins
lc() { printf '%s' "$1" | tr 'A-Z' 'a-z'; }
# orgown <org>: the login is an active owner (admin) of it, else a refusal
orgown() { [ "$(ghc api "orgs/$SOWN/memberships/$LOGIN" --jq '.state + " " + .role' 2>/dev/null)" = 'active admin' ] || gref "you ($LOGIN) are not an owner of $SOWN: a share goes only to your own account or an organisation you own"; }
# sowned: SREPO read private (its visibility PRIVATE, never INTERNAL or PUBLIC) and owned by the login, or by an organisation the login owns (SORG yes); a read that fails refuses, nothing written
sowned() { _v=$(ghc repo view "$SREPO" --json visibility,isInOrganization,owner --jq '[.visibility, .isInOrganization, .owner.login] | map(tostring) | join(" ")' 2>/dev/null) || gref "$SREPO could not be read: it counts as not private, and nothing is written"
  [ "${_v%% *}" = PRIVATE ] || gref "$SREPO is not private (it reads ${_v%% *}; an internal one is seen by its whole enterprise): nothing is written"; _o=${_v##* }; _g=${_v#* }; _g=${_g%% *}
  [ "$(lc "$_o")" = "$(lc "$SOWN")" ] || gref "$SREPO reads as owned by $_o: nothing is written"
  if [ "$_g" = true ]; then SORG=yes; orgown; else SORG=no; [ "$(lc "$_o")" = "$(lc "$LOGIN")" ] || gref "$SREPO is owned by $_o, not by you ($LOGIN): a share goes only to your own account or an organisation you own"; fi; }
sname() { case "${2:-}" in ''|.|..|*[!A-Za-z0-9._-]*) gref "the $1 '${2:-}' is not a plain name (letters, digits, . _ -)" ;; esac; }

# GM-2 T3: GitHub manual's first post, in the project's own issue form (issue-form:, a file of ViD's repository read at HEAD), its
# placeholders lib.sh's FKN, and its title filled by lib.sh's titlefill (FKN and the title-only TFX);
# {full-ticket}, {blocked-by}, {not-yet-ticketed},
# {fakes}, and {tests} or one of its kinds, are in every form (GM M4, M7)
# formfill <ticket file>: the form filled for the ticket, read from local files alone, before anything is posted; a form that cannot be
# filled refuses, naming why. Sets FM (the form's path), FH (its hash), FT (the title), FIP (issue-parent:, or empty for none), and
# writes $W/fb (the body), $W/fr (the record, `<placeholder>\t<the line it was filled with>` a line, in the form's order), $W/fbl (the
# tickets the step waits on that have one (lib.sh waitson): the blocked-by links), $W/fla (the tickets whose step waits on this one: their links,
# added later) and $W/fid (the test ids the body names)
formfill() {
  FM=$(skey issue-form); [ -n "$FM" ] || gref ".vid/tw/settings names no issue-form: — a ticket posted in the project's own issue form is amended in it — nothing posted"
  [ "$(git cat-file -t "HEAD:$FM" 2>/dev/null)" = blob ] || gref "issue-form: $FM is not a file committed at HEAD: commit it in ViD's repository — nothing posted"
  FH=$(git rev-parse "HEAD:$FM"); git show "HEAD:$FM" | tr -d '\r' > "$W/form" || gref "issue-form: $FM could not be read — nothing posted"
  FIP=$(skey issue-parent); case $FIP in none|'') FIP='' ;; *[!0-9]*) gref "issue-parent: $FIP is not an issue number, or none — nothing posted" ;; esac
  _fs=$(sed -n 's/^- step: //p' "$1" | head -n 1); _fa=$(applied)
  # the plan's steps (RUN-STATE's block, as the writer reads it, a tab read as a space): id, name, builds-on,
  # lane, fakes, the first module (FP-P1 F-38); and the tickets published, not withdrawn
  # GM-3 U4: a step the plan no longer holds (a ticket left with only retired tests) is read from the newest
  # recorded plan that held it, as the writer reads it
  _fsp() { tr '\t' ' ' | awk -F'|' 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s } /^[ \t]*step[ \t]/ { id = tr($1); sub(/^step[ \t]+/, "", id); nm = bo = ln = fk = ""
      md = ""; for (i = 2; i <= NF; i++) { x = tr($i); if (x ~ /^name:/) nm = tr(substr(x, 6)); else if (x ~ /^builds-on:/) bo = tr(substr(x, 11)); else if (x ~ /^lane:/) ln = tr(substr(x, 6)); else if (x ~ /^fakes:/) fk = tr(substr(x, 7)); else if (x ~ /^modules:/) { split(tr(substr(x, 9)), mm, /[ ,]+/); md = mm[1] } }
      gsub(/,/, " ", bo); gsub(/,/, " ", fk); if (bo == "-") bo = ""; if (fk == "-") fk = ""; print id "\t" nm "\t" bo "\t" ln "\t" fk "\t" md }'; }
  plan_block | _fsp > "$W/fs"
  if manual && ! awk -F'\t' -v s="$_fs" '$1 == s { f = 1 } END { exit !f }' "$W/fs"; then
    for _h in $(grep '^plan-change ' .vid/metrics-events 2>/dev/null | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p' | sed -n '1!G;h;$p'); do
      grep -qE "^[[:space:]]*step[[:space:]]+$_fs[[:space:]]*[|]" ".vid/plans/$_h.plan" 2>/dev/null || continue; _fsp < ".vid/plans/$_h.plan" | awk -F'\t' -v s="$_fs" '$1 == s' >> "$W/fs"; break; done; fi
  awk -F'\t' -v s="$_fs" '$1 == s { f = 1 } END { exit !f }' "$W/fs" || gref "the ticket's step $_fs is no step of the plan — nothing posted"
  awk 'function kv(k,   i) { for (i = 3; i <= NF; i++) if (index($i, k "=") == 1) return substr($i, length(k) + 2); return "" }
    $1 == "withdrawn" { W[$2] = 1 } $1 == "published" && $2 ~ /^[0-9]+$/ && !($2 in S) { S[$2] = kv("step"); O[++n] = $2 }
    END { for (i = 1; i <= n; i++) if (!(O[i] in W)) print O[i] "\t" S[O[i]] }' .vid/tw/log 2>/dev/null > "$W/ftk" || :
  _fn=$(awk -F'\t' -v s="$_fs" '$1 == s { print $2 }' "$W/fs" | awk "$PROF"' { print profx($0) }')   # FIX-BATCH-T3 (§7): {name}, the plan's, its words of lib.sh's list blanked as the ticket's title
  cut -f1,3,5 "$W/fs" | waitson > "$W/fw"; _fb=$(awk -F'\t' -v s="$_fs" '$1 == s { print $2 }' "$W/fw")
  _fl=$(awk -F'\t' -v s="$_fs" '$1 == s { print $4 }' "$W/fs"); _fk=$(awk -F'\t' -v s="$_fs" '$1 == s { print $5 }' "$W/fs")
  : > "$W/fbl"; _fy=''; for _b in $(printf '%s\n' "$_fb" | tr ' ' '\n' | grep -v '^$'); do _t=$(awk -F'\t' -v s="$_b" '$2 == s { print $1 }' "$W/ftk")
    if [ -n "$_t" ]; then printf '%s\n' "$_t" >> "$W/fbl"; else _fy="$_fy${_fy:+, }$_b"; fi; done
  awk -F'\t' -v s="$_fs" 'FILENAME == ARGV[1] { if ($2 == s) D[$1] = 1; next } ($2 in D) { print $1 }' "$W/fw" "$W/ftk" > "$W/fla"
  # the tests by kind, each id's kind as the applied INVENTORY.md gives it (a line opening rule, difference, hostility or seam), else row;
  # its vid-inventory blocks' lines alone, as next.sh's invat reads them
  { git show "$_fa:INVENTORY.md" 2>/dev/null || :; } | awk '/^```vid-inventory/ { b = 1; next } b && /^```/ { b = 0; next } b && !/^[ \t]*(#|$|grammar:)/' | awk -F'|' 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s } NF > 1 { k = tr($1); if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) print tr($2) "\t" k; else print k "\trow" }' > "$W/fki"
  sed -n 's/^- rows: //p' "$1" | head -n 1 | tr ' ' '\n' | grep -v '^$' > "$W/frw" || { manual && grep -q '^- [A-Z][A-Z0-9]*-[0-9][0-9A-Z-]* marks: retired; ' "$1"; } || gref "the ticket names no rows — nothing posted"   # GM-3 U4: or only retired tests, listed
  awk -F'\t' 'FILENAME == ARGV[1] { if (!($1 in K)) K[$1] = $2; next } { print $1 "\t" (($1 in K) ? K[$1] : "row") }' "$W/fki" "$W/frw" > "$W/frk"
  ids() { paste -sd , - | sed 's/,/, /g'; }
  # the requirement ids the ticket's Requirements section quotes (the answers they cite left out)
  _fq=$(awk '/^## / { s = substr($0, 4); next } s == "Requirements" && /^The answers they cite:/ { s = "" } s == "Requirements" && /^> / { id = substr($0, 3); sub(/[ \t]*\|.*/, "", id); if (id ~ /^[A-Z][A-Z0-9]*-[0-9]+$/) print id }' "$1" | ids)
  { printf '{name}\t%s\n{step}\t%s\n{stage}\t%s\n{lane}\t%s\n{scope}\t%s\n{requirements}\t%s\n' "$_fn" "$_fs" "$(sed -n 's/^- stage: //p' "$1" | head -n 1)" "$_fl" "$(awk -F'\t' -v s="$_fs" '$1 == s { print $6; exit }' "$W/fs")" "$_fq"
    printf '{tests}\t%s\n' "$(cut -f1 "$W/frk" | ids)"; for _k in row rule difference hostility seam; do printf '{tests:%s}\t%s\n' "$_k" "$(awk -F'\t' -v k="$_k" '$2 == k { print $1 }' "$W/frk" | ids)"; done
    printf '{blocked-by}\t%s\n{not-yet-ticketed}\t%s\n{fakes}\t%s\n' "$(sed 's/^/#/' "$W/fbl" | ids | grep . || echo none)" "${_fy:-none}" "$(printf '%s\n' "$_fk" | tr ' ' '\n' | grep -v '^$' | ids | grep . || echo none)"
    printf '{parent}\t%s\n{full-ticket}\t%s\n' "${FIP:+#$FIP}" 'The full ticket is in the comments below.'; } > "$W/fv"
  # the body: each placeholder line filled, left out when its filling is empty; any other line as it stands
  awk -v V="$W/fv" -v K="$FKN" -v R="$W/fr" -v E="$W/fe" 'BEGIN { FS = "\t"; while ((getline l < V) > 0) { split(l, a, "\t"); X[a[1]] = substr(l, length(a[1]) + 2) } FS = " " }
    NR == 1 { next } { t = $0; gsub(/^[ \t]+|[ \t]+$/, "", t) }
    t ~ /^\{[a-z][a-z:-]*\}$/ && index(K, " " t " ") { print t "\t" X[t] > R; if (X[t] != "") print X[t]; next }
    t ~ /^\{[^{}]*\}$/ { print "an unknown placeholder " t " (line " NR ")" > E; exit }
    match($0, /\{[a-z][a-z:-]*\}/) { p = substr($0, RSTART, RLENGTH); if (index(K, " " p " ")) print "the placeholder " p " shares its line with other text (line " NR "): each placeholder is a whole line" > E; else print "an unknown placeholder " p " (line " NR ")" > E; exit }
    { print }' "$W/form" > "$W/fb"
  [ ! -s "$W/fe" ] || gref "issue-form: $FM: $(head -n 1 "$W/fe") — nothing posted"
  for _p in '{full-ticket}' '{blocked-by}' '{not-yet-ticketed}' '{fakes}'; do cut -f1 "$W/fr" | grep -qxF "$_p" || gref "issue-form: $FM holds no $_p line, which every ticket's body needs — nothing posted"; done
  cut -f1 "$W/fr" | grep -q '^{tests' || gref "issue-form: $FM holds no {tests} line (nor one of its kinds), which every ticket's body needs — nothing posted"
  # the title: the form's first line, `# ` left out, its placeholders filled
  FT=$(titlefill "$W/fv" < "$W/form" 2> "$W/fe") ||
    gref "issue-form: $FM: $(head -n 1 "$W/fe") — nothing posted"
  [ -n "$(printf '%s' "$FT" | tr -d '[:space:]')" ] || gref "issue-form: $FM: its first line, the title, is empty once filled — nothing posted"
  # the test ids the body names, each a whole word: the applied inventory's, and the ticket's rows
  { cut -f1 "$W/fki"; cat "$W/frw"; } | sort -u > "$W/fall"
  awk -v I="$W/fall" 'BEGIN { while ((getline l < I) > 0) A[l] = 1 } { m = split($0, w, /[^A-Za-z0-9_-]+/); for (i = 1; i <= m; i++) if (w[i] in A) print w[i] }' "$W/fb" | sort -u > "$W/fid"; }

# GM-2 T5: bodyids <body> <rows file…>: the test ids the body names, each a whole word: the applied inventory's (its blocks' lines) and
# the rows given, sorted, unique
bodyids() { _bf=$1; shift; { { git show "$(applied):INVENTORY.md" 2>/dev/null || :; } | awk '/^```vid-inventory/ { b = 1; next } b && /^```/ { b = 0; next } b && !/^[ \t]*(#|$|grammar:)/' |
      awk -F'|' 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s } NF > 1 { k = tr($1); print (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) ? tr($2) : k }'; cat "$@"; } | grep -v '^$' | sort -u > "$W/bu"
  awk -v I="$W/bu" 'BEGIN { while ((getline l < I) > 0) A[l] = 1 } { m = split($0, w, /[^A-Za-z0-9_-]+/); for (i = 1; i <= m; i++) if (w[i] in A) print w[i] }' "$_bf" | LC_ALL=C sort -u; }
# GM-2 T5: refill <record> <form>: the body ViD wrote, rebuilt from the form as first posted (<form>, the body's lines after its title
# line) with each placeholder line filled from the record (`<placeholder>\t<its filling>`, in the form's order; left out when
# empty), is diffed line by line (the longest common subsequence) against the body as GitHub holds it ($W/ob0, compared with its
# carriage returns left out). Each placeholder line the diff keeps in common is replaced by its new filling ($W/fv, formfill's; left
# out when empty), with that line's own ending; every other line of the body stands as it is, byte for byte,
# so equal fillings, or a team copy of a placeholder's line, never move a filling; a placeholder line two body
# lines could stand for equally (a tie: each matched in an alignment as long, G the common lines before and L those after) is left,
# never guessed. Writes $W/nb (the body), $W/nfr (the
# record: the new filling where refilled, the old one elsewhere), $W/left (each placeholder whose line was not found as written) and,
# FP-P1 F-39, $W/lefte (each test placeholder empty at the first post, so left out of the body, whose new filling is not empty;
# emptied by the caller when the amendment adds and takes out no test)
refill() { awk -v R="$1" -v FM="$2" -v V="$W/fv" -v NB="$W/nb" -v NF_="$W/nfr" -v LF="$W/left" -v LE="$W/lefte" 'BEGIN { FS = "\t"
      while ((getline l < V) > 0) { split(l, a, "\t"); X[a[1]] = substr(l, length(a[1]) + 2) }
      while ((getline l < R) > 0) { split(l, a, "\t"); P[++k] = a[1]; O[k] = substr(l, length(a[1]) + 2) } FS = " "
      q = 0; f = 0; while ((getline l < FM) > 0) { sub(/\r$/, "", l); if (++f == 1) continue; t = l; gsub(/^[ \t]+|[ \t]+$/, "", t)
        if (q < k && t == P[q + 1]) { q++; if (O[q] == "") continue; A[++n] = O[q]; E[n] = q } else A[++n] = l } }
    { C[++m] = $0; B[m] = $0; sub(/\r$/, "", B[m]) }
    END { for (i = n + 1; i >= 1; i--) for (j = m + 1; j >= 1; j--) { if (i > n || j > m) L[i, j] = 0; else if (A[i] == B[j]) L[i, j] = L[i + 1, j + 1] + 1; else L[i, j] = (L[i + 1, j] >= L[i, j + 1]) ? L[i + 1, j] : L[i, j + 1] }
      for (i = 0; i <= n; i++) for (j = 0; j <= m; j++) { if (!i || !j) G[i, j] = 0; else if (A[i] == B[j]) G[i, j] = G[i - 1, j - 1] + 1; else G[i, j] = (G[i - 1, j] >= G[i, j - 1]) ? G[i - 1, j] : G[i, j - 1] }
      i = 1; j = 1; while (i <= n && j <= m) { if (A[i] == B[j] && L[i, j] == L[i + 1, j + 1] + 1) { if (i in E) { c = 0; for (h = 1; h <= m; h++) if (A[i] == B[h] && G[i - 1, h - 1] + 1 + L[i + 1, h + 1] == L[1, 1]) c++
            if (c == 1) { U[j] = E[i]; M[E[i]] = 1 } } i++; j++ } else if (L[i + 1, j] >= L[i, j + 1]) i++; else j++ }
      printf "" > NB; for (j = 1; j <= m; j++) { if (j in U) { e = U[j]; v = (P[e] in X) ? X[P[e]] : O[e]; cr = (C[j] ~ /\r$/) ? "\r" : ""; if (v != "") print v cr > NB } else print C[j] > NB }
      printf "" > LF; printf "" > LE; for (e = 1; e <= k; e++) { v = ((e in M) && (P[e] in X)) ? X[P[e]] : O[e]; print P[e] "\t" v > NF_
        if (!(e in M)) { if (O[e] != "") print P[e] > LF; else if (P[e] ~ /^\{tests[:}]/ && (P[e] in X) && X[P[e]] != "") print P[e] > LE } } }' "$W/ob0"; }
CMD=${1:-}; [ $# -gt 0 ] && shift
case "$CMD" in
  access)   # v0.26.10.12.3.1 (PE R3): what ViD can reach, read only; it reports and never refuses
    [ $# -eq 0 ] || usage; M=0; B=0
    say() { M=$((M + 1)); [ "$1" = ok ] || B=$((B + 1)); shift; echo "access $*"; }
    words() { tr '\n' ' ' < "$1" | sed 's/[[:space:]]*$//'; }
    # aso (call-cost part 4): a sign-in kept for the call and found lost by a view that failed (signchk) ends the check as a failing
    # sign-in check does, gh's words said, no later view made
    aso() { [ -f "$W/signout" ] || return 0; say no "gh — not signed in: $(words "$W/signout")"; echo "access: $B of $M not ready"; exit 0; }
    # call-cost part 4 (C6, K8): in a call, the sign-in the connect checked, and each repository's one view kept (one view of the three)
    if [ -n "$VCF" ] && [ -s "$VCF/auth" ]; then say ok 'gh — signed in'; AUTHK=yes; AUTHF=$VCF/auth
    elif ghauth "$W/auth"; then say ok 'gh — signed in'; [ -z "$VCF" ] || put "$VCF/auth" < "$W/auth" 2>/dev/null || :
    else say no "gh — not signed in: $(words "$W/auth")"; echo "access: $B of $M not ready"; exit 0; fi
    vlkeep "$(ghme)" || :   # SPEC-ON-GITHUB R7: every start's, so that one with no home starts no script of its own for it
    for k in repo spec-repo; do   # GM-4 J5: the private spec repository in both layouts; FB-3 B2: but with one repository in GitHub manual
      [ "$k" = repo ] || ! xlocal || continue
      n=$(twkey "$k")
      if [ -z "$n" ]; then say no "$k — not set yet"; continue; fi
      if Q=$(rkept "$n" 4 3); then V=${Q%%"$(printf '\t')"*}; P=${Q#*"$(printf '\t')"}
      elif Q=$(ghc repo view "$n" --json viewerPermission,isPrivate,url --jq '"\(.viewerPermission)\t\(.isPrivate)\t\(.url)"' 2> "$W/e") && V=$(printf '%s\n' "$Q" | cut -f1) && [ -n "$V" ]; then
        P=$(printf '%s\n' "$Q" | cut -f2); rkeep "$n" "$(printf '%s\n' "$Q" | cut -f3)" "$P" "$V"; else Q=''; fi; aso
      if [ -n "$Q" ]; then
        v=public; [ "$P" = true ] && v=private
        # the code repository's contents (L-41): one read of its empty flag and its open issues' and pull requests' counts; said
        # when it is not empty or has any open, so the owner sees it before the first ticket; an answer out of that form says nothing
        H=''; [ "$k" != repo ] || ! Q=$(ghc repo view "$n" --json isEmpty,issues,pullRequests --jq '"\(.isEmpty) \(.issues.totalCount) \(.pullRequests.totalCount)"' 2> /dev/null) ||
          H=$(printf '%s\n' "$Q" | awk '{ n++; e = $1; i = $2; p = $3; f = NF } END { if (n == 1 && f == 3 && (e == "true" || e == "false") && i ~ /^[0-9]+$/ && p ~ /^[0-9]+$/ && (e == "false" || i + p > 0))
            printf "; holds %scommits, %d open issues, %d open pull requests", (e == "true" ? "no " : ""), i, p }'); aso
        if [ "$k" = repo ] || [ "$v" = private ]; then say ok "$k $n — reached, $V, $v$H"; else say no "$k $n — public: spec-setup refuses it"; fi
      elif [ "$k" = repo ]; then say no "$k $n — not reached: $(words "$W/e"); the connect makes it if it does not exist yet"   # FB-2 A1
      else say no "$k $n — not reached: $(words "$W/e"); spec-setup makes it if it does not exist yet"; fi
    done
    if [ "$B" = 0 ]; then echo 'access: ok'; else echo "access: $B of $M not ready"; fi; exit 0 ;;

  tw-sync)   # v0.26.10.12.3 (R9): the code repository's main and TW's open tickets
    tw; U=$(rurl "$REPO" 2>/dev/null) && [ -n "$U" ] || gref "no access to $REPO: gh repo view $REPO failed"
    M=$(codemain) || gref "the code repository's main could not be read (git ls-remote): nothing recorded"; O=''   # v0.26.10.28.2 (R3): none is an empty repository alone
    # EW-0 (ENGINEERS-WATCH): the published tickets' states read as tickets reads them, never every open issue: the ticket-labelled list, then a
    # direct view of each ticket on record the list lacks (its label gone, or the search index behind), so no published ticket drops out
    ghc issue list -R "$REPO" --label "${PFX}ticket" --state open --limit 1000 --json number --jq '.[].number' > "$W/on" || gref 'the open tickets could not be read'
    # GM-4 E4: an accepted ticket (its merge on record in merges) reads as closed to the writer, its issue open until the step's close
    for n in $(awk '$1 == "published" { print $2 }' .vid/tw/log 2>/dev/null | sort -un); do grep -q "^withdrawn $n " .vid/tw/log && continue; awk -F'\t' -v n="$n" '$2 == n { f = 1 } END { exit !f }' .vid/decide/merges 2>/dev/null && continue
      grep -qx "$n" "$W/on" || { ghc issue view "$n" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))' > "$W/st" 2> "$W/e" || { ! grep -qi 'could not resolve to an issue' "$W/e" || continue; sed 's/^/    /' "$W/e" >&2; gref "#$n could not be read"; }; [ "$(cut -f1 "$W/st" | tr -d '\r')" = OPEN ] || continue; }; O="$O${O:+,}$n"; done   # one GitHub has no issue of is not open, as tickets reads it
    twlog "sync main=${M:-none} open=${O:--} at=$(now)"; echo "ViD github: synced — main ${M:-none}, open tickets ${O:-none}"; exit 0 ;;

  tw-post)   # v0.26.10.12.3 (R3, R7–R9): a written ticket published, or open ticket <n> amended in place
    tw; A=''; if [ "${1:-}" = --amend ]; then A=${2:-}; shift 2; fi
    # GM-2 T3: a post takes the owner's words (--words), and may take a title in them (--title); GM-4 K1: in either mode, the words
    # required in GitHub manual alone (GM M16: each post there is the owner's yes) and kept on the log line whenever given
    WO=''; WS=''; TI=''; while [ $# -gt 1 ]; do case $1 in --words) WO=$2; WS=1 ;; --title) TI=$2 ;; *) break ;; esac; shift 2; done
    [ -z "$WS" ] || [ -n "$(printf '%s' "$WO" | tr -d '[:space:]')" ] || manual || WS=''   # GitHub auto: blank words are no words
    WQ=$(printf '%s' "$WO" | tr '\t\n\r' '   ' | tr '"' "'")
    F=${1:-}; { ! manual || [ $# -eq 1 ]; } && [ -f "$F" ] && [ -f "${F%.md}.meta" ] || usage   # a trailing argument refused in GitHub manual alone
    # GM-4 F6: the form of a post comes from the setup alone. An amendment takes GM-2 T5's way (the body read, changed only where ViD's
    # own text stands, every part a comment) for a ticket posted in the issue form, in either mode, and in GitHub manual for every ticket
    # (GM-2 T5: there the team may change the body); else, in GitHub auto, part 1 is the body again, as today
    [ -z "$A" ] || [ -z "$TI" ] || gref "an amendment never changes the ticket's title (no --title with --amend) — nothing posted"
    FA=''; if [ -n "$A" ] && { manual || [ -f ".vid/tw/form/issue-$A" ]; }; then FA=1   # GM-2 T5, T6
      ! manual || { [ -n "$WS" ] && [ -n "$(printf '%s' "$WO" | tr -d '[:space:]')" ]; } || gref "in GitHub manual a ticket is amended only on the owner's words (tw-post --amend $A --words \"<their words>\") — nothing posted"; fi
    # GM-2 T3; GM-4 F6: a first post goes out in the project's own form when issue-form: is set, in either mode, else part 1 is its body;
    # in GitHub manual on the owner's words (GM M16); checked before anything is read or posted
    # a task (the DevAgent communication design §4.3) has no rows for a form to list: never the project's form, and its gate the settings alone; HTK,
    # the DevAgent its meta's to= names, or, with -, the stage holder while routing; any other first post's its step's lane's holder, none for a step
    # the plan does not hold. The holder's label goes on last, once the ticket is whole and on record (docs/specs/FLOW-WAITS-SPEC.md, B'): dm.sh next claims by it
    MK=$(kv "$(sed -n 1p "${F%.md}.meta")" kind); [ "$MK" = task ] || MK=''; HTK=''
    if [ -n "$MK" ] && [ -z "$A" ]; then HTK=$(kv "$(sed -n 1p "${F%.md}.meta")" to); if [ "$HTK" = - ]; then askhold; else mkdir -p .vid/decide; touch .vid/decide/holder-labels; holdlab; fi
    elif [ -z "$A" ]; then _hs=$(kv "$(sed -n 1p "${F%.md}.meta")" step); ! plan_block | awk -v s="$_hs" '$1 == "step" && $2 == s { f = 1 } END { exit !f }' || askhold "$_hs"; fi
    FP=''; if [ -z "$A" ]; then
      ! manual || { [ -n "$WS" ] && [ -n "$(printf '%s' "$WO" | tr -d '[:space:]')" ]; } || gref "in GitHub manual a ticket goes out only on the owner's words (tw-post --words \"<their words>\") — nothing posted"
      if [ -z "$MK" ] && [ -n "$(skey issue-form)" ]; then FP=1; formfill "$F"; [ -z "$TI" ] || FT=$(printf '%s' "$TI" | tr '\t\n' '  '); fi; fi
    # FP-P1 F-38: a first post's --title is its title without the form too; in GitHub manual every ticket title a first post gives
    # (a publish, a fix, a reached or a follow-up ticket) matches the setup's title-rule: when one is set, checked here, before anything
    # is read or posted. An amendment keeps its title and is never checked
    TT=$(sed -n '1s/^# //p' "$F"); [ -n "$A" ] || [ -n "$FP" ] || [ -z "$TI" ] || TT=$(printf '%s' "$TI" | tr '\t\n' '  ')
    TRU=$(skey title-rule); if [ -z "$A" ] && [ -n "$TRU" ] && manual; then _tt=$TT; [ -z "$FP" ] || _tt=$FT
      if ! printf '%s\n' "$_tt" | grep -Eq -- "$TRU" 2> /dev/null; then
        case " $(sed -n 1p "${F%.md}.meta") " in *' kind=fix '*|*' kind=reached '*) gref "the title \"$_tt\" does not match the team's title rule (title-rule: $TRU): change the issue form's first line (issue-form: $(skey issue-form)) so it gives one that does — nothing posted" ;;
          *) gref "the title \"$_tt\" does not match the team's title rule (title-rule: $TRU): give one that does with --title \"<title>\" — nothing posted" ;; esac; fi; fi
    rhead   # 0.26.10.29.2 (R12)
    { sh "$HERE/writer.sh" gate $MK && sh "$HERE/writer.sh" check "$F" && sh "$HERE/writer.sh" fresh "$F" $A; } > "$W/ck" 2>&1 || { sed 's/^/    /' "$W/ck" >&2; gref "the gate is shut, the check refuses $F, or it is stale — nothing posted"; }
    X=$(sed -n 's/^- export: //p' "$F" | head -n 1); exptree; specgit
    if manual; then   # GM-2 T1: the export's own paths alone: the ticket's export, on main's history, and main each hold there what the export holds now
      [ -n "$SM" ] && git --git-dir="$SG" rev-parse -q --verify "$X^{commit}" > /dev/null 2>&1 && git --git-dir="$SG" merge-base --is-ancestor "$X" "$SM" 2>/dev/null &&
        [ "$(mtree "$X" "$TR")" = "$(git --git-dir="$SG" rev-parse "$X^{tree}")" ] && [ "$(mtree "$SM" "$TR")" = "$(git --git-dir="$SG" rev-parse "$SM^{tree}")" ] ||
        gref "the ticket's export ${X:-none} does not hold, at the export's own paths, the applied version $(if xlocal; then echo "ViD's newest export"; else echo "the spec repository's main"; fi) holds: sh checks/github.sh spec-export, then write it again"
    else [ -n "$SM" ] && [ "$X" = "$SM" ] && [ "$(git --git-dir="$SG" rev-parse "$SM^{tree}")" = "$TR" ] || gref "the ticket's export ${X:-none} is not the spec repository's main at ViD's HEAD: sh checks/github.sh spec-export, then write it again"; fi
    [ -z "$A" ] || oprs "$A" > "$W/opn"   # 0.26.10.29.2 (R11): its pull requests read whole before anything is posted
    if [ -n "$FA" ]; then   # GM-2 T5: the body as GitHub holds it, read before anything is posted; the form refilled from the new writing
      # $W/ob0 keeps the body's bytes, its line endings among them; $W/ob, with its carriage returns left out,
      # is for comparing alone
      ghc issue view "$A" -R "$REPO" --json body --jq .body > "$W/ob0" || gref "the body of #$A could not be read — nothing posted"; tr -d '\r' < "$W/ob0" > "$W/ob"
      BK=part1; if [ -f ".vid/tw/form/issue-$A" ]; then BK=form; formfill "$F"
        # the form as first posted: the hash on the ticket's first published line
        FHP=$(awk -v n="$A" '$1 == "published" && $2 == n { print; exit }' .vid/tw/log | tr ' ' '\n' | sed -n 's/^form=//p' | head -n 1)
        git cat-file -p "$FHP" > "$W/form0" 2>/dev/null || gref "the form #$A was first posted in (${FHP:-no hash}) could not be read — nothing posted"
      elif grep -qE "^published $A .* taken-over=comments( |\$)" .vid/tw/log; then BK=team
        # with issue-form: set, the ticket's old form record derived from the writing ViD recorded for it, by formfill, and the
        # new writing's {tests…} fillings, each formfill in a subshell (a refusal ends it alone) and kept in files of their own
        # ($W/tofr, $W/toform; $W/tofv): BK=tsd, its {tests…} lines alone refilled below; either fill refused, BK=team as ever
        if [ -n "$(skey issue-form)" ] && [ -f ".vid/tw/out/issue-$A.md" ] &&
          ( formfill ".vid/tw/out/issue-$A.md" && cp "$W/fr" "$W/tofr" && cp "$W/form" "$W/toform" ) > /dev/null 2>&1 &&
          ( formfill "$F" && { grep '^{tests' "$W/fv" > "$W/tofv" || :; } ) > /dev/null 2>&1; then BK=tsd; fi; fi
      awk -v n="$A" '($1 == "published" || $1 == "amended") && $2 == n { l = $0 } END { print l }' .vid/tw/log | tr ' ' '\n' | sed -n 's/^rows=//p' | tr , '\n' | grep -v '^-*$' > "$W/or" || :
      kv "$(sed -n 1p "${F%.md}.meta")" rows | tr , '\n' | grep -v '^-*$' > "$W/nr" || :
      grep -vxF -f "$W/or" "$W/nr" > "$W/ad" || :; grep -vxF -f "$W/nr" "$W/or" > "$W/to" || :
      # the team's own additions: an added test the body names now that no post or amendment of ViD's put there
      # (the kept body read through a file that always exists, empty for a ticket taken over)
      : > "$W/kb0"; [ ! -f ".vid/tw/body/issue-$A" ] || cp ".vid/tw/body/issue-$A" "$W/kb0"
      bodyids "$W/ob" "$W/or" "$W/nr" | grep -xF -f "$W/ad" | grep -vxF -f "$W/kb0" > "$W/ta" || :
      # a ticket with no kept body (taken over) has one seeded first with what phase 1 reads the body held
      # (next.sh changes' `was`): the ids part 1 of the recorded writing names when the body opens with ViD's part-1 header, else the
      # log line's rows, so a team removal not yet answered stays listed after this amendment
      : > "$W/seed"; if [ ! -f ".vid/tw/body/issue-$A" ]; then
        if head -n 1 "$W/ob" | grep -qE "^Ticket #$A, part 1 of [0-9]+, writing [0-9a-f]+\.\$"; then rm -rf "$W/op1"
          if grep -q "^Ticket #$A, part 1 of [0-9]*, writing " ".vid/tw/out/issue-$A.md" 2>/dev/null; then awk -v n="$A" 'index($0, "Ticket #" n ", part 1 of ") == 1 { on = 1; next } on && index($0, "Ticket #" n ", part ") == 1 { exit } on' ".vid/tw/out/issue-$A.md" > "$W/op1.md"
          else sh "$HERE/writer.sh" parts ".vid/tw/out/issue-$A.md" "$A" "$W/op1" > /dev/null 2>&1 && cp "$W/op1/part-1.md" "$W/op1.md" || : > "$W/op1.md"; fi
          bodyids "$W/op1.md" "$W/or" > "$W/seed"
        else cp "$W/or" "$W/seed"; fi; fi
      # the part-1 header ViD wrote, exactly: the one its last amendment wrote (.vid/tw/head/issue-<n>), else
      # the header of the writing posted (a take-over's parts= and writing=, or the log line's parts= and the recorded writing's hash)
      EH=''; if [ "$BK" = part1 ]; then if [ -f ".vid/tw/head/issue-$A" ]; then EH=$(sed -n 1p ".vid/tw/head/issue-$A")
        else _tl=$(awk -v n="$A" '($1 == "published" || $1 == "amended") && $2 == n { l = $0 } END { print l }' .vid/tw/log); _tp=$(kv "$_tl" parts); _tw=$(kv "$_tl" writing)
          [ -n "$_tw" ] || _tw=$(git hash-object ".vid/tw/out/issue-$A.md" 2>/dev/null | cut -c1-12); EH="Ticket #$A, part 1 of $_tp, writing $_tw."; fi; fi
      SZ=$(sh "$HERE/writer.sh" topup "$(grep -c . "$W/ad")" "$(grep -c . "$W/or")") || gref "writer.sh topup failed — nothing posted"; fi
    # GM-2 T3: the ids of the tickets its step builds on, read before anything is posted
    : > "$W/fbi"; [ -z "$FP" ] || for b in $(cat "$W/fbl"); do i=$(ghc api "repos/$REPO/issues/$b" --jq .id) && [ -n "$i" ] || gref "the id of #$b, the ticket of a step this one builds on, could not be read — nothing posted"; echo "$i" >> "$W/fbi"; done
    ghc label create "${PFX}ticket" -R "$REPO" --force --description "$(lword ticket)" > /dev/null || gref "the label ${PFX}ticket could not be made"
    ghc label create "${PFX}blocked" -R "$REPO" --force --description 'ViD: a question stops this' > /dev/null || gref "the label ${PFX}blocked could not be made"
    if [ -n "$FP" ]; then   # GM-2 T3: the issue made with the filled form as its body
      N=$(PKIND=ticket ghc issue create -R "$REPO" --title "$FT" --body-file "$W/fb" --label "${PFX}ticket" | num_of_url) && [ -n "$N" ] || gref "the issue for $F could not be made"
    elif [ -n "$A" ]; then N=$A; else printf 'ViD is writing this ticket; its body follows in a moment.\n' > "$W/ph"
      N=$(PKIND=ticket ghc issue create -R "$REPO" --title "$TT" --body-file "$W/ph" --label "${PFX}ticket" | num_of_url) && [ -n "$N" ] || gref "the issue for $F could not be made"; fi
    sed "s/^- number: .*/- number: $N/" "$F" > "$W/t.md"; sh "$HERE/writer.sh" parts "$W/t.md" "$N" "$W/p" > "$W/pl" || gref "the parts of $F could not be made"
    # GM-2 T3: in the form every part is a comment, part 1 among them; else part 1 is the body, as today
    if [ -n "$FP" ] || [ -n "$FA" ]; then cp "$W/pl" "$W/pc"; else ghc issue edit "$N" -R "$REPO" --title "$TT" --body-file "$(sed -n 1p "$W/pl")" > /dev/null || gref "the body of #$N could not be written"; sed 1d "$W/pl" > "$W/pc"; fi
    : > "$W/cu"; for p in $(cat "$W/pc"); do ghc issue comment "$N" -R "$REPO" --body-file "$p" >> "$W/cu" || gref "a part of #$N could not be posted"; done
    if [ -n "$FA" ]; then   # GM-2 T5: the body changed only where ViD's own text stands as ViD wrote it
      : > "$W/left"; : > "$W/lefte"; cp "$W/ob0" "$W/nb"; H2=$(sed -n '1s/.*, writing \([0-9a-f]*\)\.$/\1/p' "$(sed -n 1p "$W/pl")")
      if [ "$BK" = form ]; then refill ".vid/tw/form/issue-$A" "$W/form0"; { [ -s "$W/ad" ] || [ -s "$W/to" ]; } || : > "$W/lefte"
      # a ticket taken over from comments, its old record derived: only its {tests…} lines refilled, by refill's own rule (a
      # line found as ViD's filling and not tied); each not found left and named, every other line untouched and never named. No
      # {tests…} line found: today's handling, the body as it stands (BK=team)
      elif [ "$BK" = tsd ]; then cp "$W/tofv" "$W/fv"; refill "$W/tofr" "$W/toform"; : > "$W/lefte"; grep '^{tests' "$W/left" > "$W/left1" || :; cat "$W/left1" > "$W/left"
        awk -F'\t' '$1 ~ /^[{]tests/ && $2 != "" { print $1 }' "$W/tofr" | grep -vxF -f "$W/left" | grep -q . || { BK=team; cp "$W/ob0" "$W/nb"; : > "$W/left"; }
      elif [ "$BK" = part1 ]; then if [ "$(head -n 1 "$W/ob")" = "$EH" ]; then   # the header exactly as ViD wrote it
          # SP-F76: the current writing before the one the body holds, so a search of the body finds it first; the header read as posted, in the
          # form before too (`…, writing <old>. This part is replaced: …`)
          NH=$(printf '%s\n' "$EH" | sed -E "s/^(Ticket #[0-9]+, part 1 of [0-9]+), writing ([0-9a-f]+)[.].*/\\1, is replaced: the current one is writing $H2 in this issue's comments. This one was writing \\2./; t
            s/^(Ticket #[0-9]+, part 1 of [0-9]+, is replaced: the current one is writing )[0-9a-f]+ /\\1$H2 /")
          { printf '%s' "$NH"; head -n 1 "$W/ob0" | grep -q "$(printf '\r')\$" && printf '\r'; printf '\n'; sed 1d "$W/ob0"; } > "$W/nb"
        else echo 'its first line' > "$W/left"; fi; fi
      cmp -s "$W/ob0" "$W/nb" || ghc issue edit "$A" -R "$REPO" --body-file "$W/nb" > /dev/null || gref "the body of #$A could not be refilled; its new part comments are posted: amend it again"; fi
    # 0.26.10.29.2 (R11): the amendment's cause and each row added, removed or changed (the meta's `tell` lines), on the issue and each open pull request
    # GM-2 T5, T6: in GitHub manual the move's cause, each test added (the team's own marked), restated or taken out, each body line left;
    # GM-4 F6: in GitHub auto, a form ticket's amendment names its cause as every amendment there does
    if [ -n "$FA" ] && manual; then { printf 'vid: amended. Cause: %s.\n\n' "$(sed -n 's/^why //p' "${F%.md}.meta")"
        if grep -q '^tell ' "${F%.md}.meta"; then sed -n 's/^tell //p' "${F%.md}.meta" | awk -v TA="$W/ta" 'BEGIN { while ((getline l < TA) > 0) A[l] = 1 } /^- added: / && ($3 in A) { $0 = $0 ", the team'"'"'s own addition" } { print }'
        else echo 'No test was added, restated or taken out.'; fi
        ! grep -q '^tell - restated: ' "${F%.md}.meta" || printf '\nEarlier results for its restated tests do not count.\n'
        _lh='Left as the team changed it:'; [ "$BK" != tsd ] || _lh='Left as it stands:'
        [ ! -s "$W/left" ] || { printf '\n%s\n' "$_lh"; sed 's/^\(.*\)$/- the body'"'"'s \1 line/; s/the body.s its first line line/the body'"'"'s first line/' "$W/left"; }
        # FP-P1 F-39: what is left is said: a placeholder empty at the first post, filled now; a taken-over body, never rewritten
        [ ! -s "$W/lefte" ] || { printf '\nNot in the body, which had none of these tests at its first post:\n'; sed 's/^/- /' "$W/lefte"; }
        [ "$BK" != team ] || { [ ! -s "$W/ad" ] && [ ! -s "$W/to" ]; } || printf '\nThis issue'"'"'s body is left as it stands: ViD keeps no record of what it wrote there, so its test lists can be older than this amendment. The ticket'"'"'s tests are those of its part comments.\n'
        [ -z "$SZ" ] || printf '\nThe top-up is over the size a ticket is written to: %s tests at its last writing; %s.\n' "$(grep -c . "$W/or")" "$SZ"; } > "$W/am"
    # FP-P3 R3: the notice names what it resets, the rows added or changed (its tell lines), or that nothing is
    elif [ -n "$A" ]; then RZ=$(sed -En 's/^tell - (added|changed): ([^ ]+).*/\2/p' "${F%.md}.meta" | paste -sd ' ' - | sed 's/ /, /g')
      if [ -n "$RZ" ]; then RZ="Earlier results for $RZ do not count; the others stand."; else RZ='Earlier results stand: no row was added or changed.'; fi
      { printf 'vid: amended %s. %s\n' "$(sed -n 's/^why //p' "${F%.md}.meta")" "$RZ"; ! grep -q '^tell ' "${F%.md}.meta" || { echo; sed -n 's/^tell //p' "${F%.md}.meta"; }; } > "$W/am"; fi
    [ -z "$A" ] || { tell "$N" "$W/am" || gref "the amendment of #$N could not be named"
      # SP-F74: the writing as `writing <id>`, alone on its line and the notice's first such words, as a team's tool searches for it. An earlier
      # notice is known by its first words alone, which stay, whatever form it was posted in
      CU=$(paste -sd ' ' "$W/cu" | sed 's/ /, /g'); if [ -n "$FA" ]; then RP="this issue's part comments $CU"; else RP="this issue's body${CU:+, then its part comments $CU}"; fi
      printf 'vid: replaced. This comment held a part of an earlier writing of this ticket. The current one is:\nwriting %s\nIt is %s.\n' "$(sed -n '1s/.*, writing \([0-9a-f]*\)\.$/\1/p' "$(sed -n 1p "$W/pl")")" "$RP" > "$W/rp"
      for c in $(ghc issue view "$N" -R "$REPO" --json comments --jq '.comments[] | .url + "\t" + (.body | split("\n") | .[0])' | tr -d '\r' | awk -F'\t' -v CU="$W/cu" 'BEGIN { while ((getline l < CU) > 0) K[l] = 1 } !($1 in K) && ($2 ~ /^Ticket #[0-9]+, part [0-9]+ of [0-9]+, writing [0-9a-f]+\.$/ || index($2, "vid: replaced.") == 1) { sub(/.*issuecomment-/, "", $1); print $1 }'); do
        ghc api -X PATCH "repos/$REPO/issues/comments/$c" -F "body=@$W/rp" > /dev/null || gref "the earlier part comment $c of #$N could not be marked replaced"; done; }
    # 0.26.10.29.2 (R3): the rows an amendment takes out of a ticket whose pull request is open, handed over (`handover`, after its amended line)
    HO=''; if [ -n "$A" ]; then awk -v n="$N" '($1 == "published" || $1 == "amended") && $2 == n { l = $0 } END { print l }' .vid/tw/log | tr ' ' '\n' | sed -n 's/^rows=//p' | tr , '\n' | grep -v '^-*$' > "$W/r0" || true
      kv "$(sed -n 1p "${F%.md}.meta")" rows | tr , '\n' > "$W/r1"; HR=$(grep -vxF -f "$W/r1" "$W/r0" | paste -sd , -); [ -z "$HR" ] || [ ! -s "$W/opn" ] || hov "$N" "$HR" || HO="handover $N pr=$(paste -sd , "$W/opn") rows=$HR"; fi
    K1=published; [ -z "$A" ] || K1=amended
    MA=''; if [ -n "$FA" ]; then MA=" added=$(paste -sd , "$W/ad" | grep . || echo -)"; [ -z "$SZ" ] || MA="$MA size=$(grep -c . "$W/ad")/$(grep -c . "$W/or")"; [ "$BK" != form ] || MA=" form=$FHP$MA"; [ -z "$WS" ] || MA="$MA words=\"$WQ\""; fi   # GM-2 §5, T6
    MW=''; [ -n "$FA" ] || [ -z "$WS" ] || MW=" words=\"$WQ\""   # GM-4 K1: the owner's words on every post that takes them
    # GM-4 E3: an amendment names the tests its notice names restated, restated=<ids>, last, when there are any
    RSD=$(sed -En 's/^tell - (restated|changed): ([^ ,]*).*/\2/p; s/^tell - added: (TASK-[^ ,]*).*/\1/p' "${F%.md}.meta" 2>/dev/null | paste -sd , -); [ -n "$A" ] && [ -n "$RSD" ] && MA="$MA restated=$RSD" || true
    # a task's done-when lines added, changed or taken out, in both modes: no landing resets one, so its amendment does (decide.sh amended); those
    # added or changed, its restated=, need a run after it (results.sh amends)
    case $(sed -n 1p "${F%.md}.meta") in 'kind=task '*) _ti=$(sed -En 's/^tell - [a-z ]+: (TASK-[^ ,]*).*/\1/p' "${F%.md}.meta" | paste -sd , -); [ -z "$A" ] || [ -z "$_ti" ] || sh "$HERE/decide.sh" amended "$N" "$_ti" > /dev/null || exit 1 ;; esac
    twlog "$K1 $N $(sed -n 1p "${F%.md}.meta") parts=$(grep -c . "$W/pl") at=$(now)${FP:+ form=$FH}$MW$MA"
    awk -v n="$N" -v t="$(now)" '$1 == "sent" { print "sent " $2 " ticket=" n " hash=" $3 " at=" t }' "${F%.md}.meta" >> .vid/tw/log; [ -z "$HO" ] || twlog "$HO at=$(now)"
    mkdir -p .vid/tw/out; put ".vid/tw/out/issue-$N.md" < "$W/t.md" || exit 1
    if [ -n "$FA" ]; then   # GM-2 T5 (§5): the refilled form record, the body's ids added to, and a `moved` line for each test taken out
      mkdir -p .vid/tw/body .vid/next; [ "$BK" != form ] || put ".vid/tw/form/issue-$N" < "$W/nfr" || exit 1
      tr -d '\r' < "$W/nb" > "$W/nbc"; { bodyids "$W/nbc" "$W/or" "$W/nr"; cat "$W/seed" "$W/kb0"; } | grep -v '^$' | LC_ALL=C sort -u > "$W/fbo"; put ".vid/tw/body/issue-$N" < "$W/fbo" || exit 1
      if [ "$BK" = part1 ] && [ ! -s "$W/left" ]; then mkdir -p .vid/tw/head; printf '%s\n' "$NH" | put ".vid/tw/head/issue-$N" || exit 1; fi
      ! manual || for r in $(cat "$W/to"); do printf '%s\tmoved\t%s\t-\t-\t%s\t%s\n' "$N" "$r" "$(now)" "$WQ" >> .vid/next/team-answers; done
      echo "ViD github: the tests of #$N: $(grep -c . "$W/ad") added, $(grep -c . "$W/to") taken out, against its $(grep -c . "$W/or") at its last writing${SZ:+; flagged: $SZ}"
      # FP-P1 F-39: what the body still holds unchanged, said to the owner in GitHub manual: `left #<n> body` (taken over, tests added or taken out), else what refill or the header left
      if ! manual; then :; elif [ "$BK" = team ]; then { [ ! -s "$W/ad" ] && [ ! -s "$W/to" ]; } || echo "left #$N body"
      elif [ -s "$W/left" ] || [ -s "$W/lefte" ]; then echo "left #$N $(cat "$W/left" "$W/lefte" | paste -sd , - | sed 's/,/, /g')"; fi; fi
    if [ -n "$FP" ]; then   # GM-2 T3 (§5): the form record and the body's ids, kept; then the links: the parent, the blocked-by ones, and those
      # this ticket adds to the earlier tickets whose step builds on its own (their bodies untouched). The post is recorded before
      # them, so a link that fails is named, the ticket kept, and never posted twice
      mkdir -p .vid/tw/form .vid/tw/body; put ".vid/tw/form/issue-$N" < "$W/fr" || exit 1
      cat "$W/fid" ".vid/tw/body/issue-$N" 2>/dev/null | LC_ALL=C sort -u > "$W/fbo"; put ".vid/tw/body/issue-$N" < "$W/fbo" || exit 1
      # every link is tried, each one that fails named, one refusal at the end; only a failed read of the
      # new issue's id makes none
      LK=''; lk() { LK="$LK${LK:+; }$1"; }; ID=$(ghc api "repos/$REPO/issues/$N" --jq .id) && [ -n "$ID" ] || { ID=''; lk "the id of #$N could not be read, so no link was made"; }
      if [ -n "$ID" ]; then [ -z "$FIP" ] || FORMPOST=yes ghc api -X POST "repos/$REPO/issues/$FIP/sub_issues" -F "sub_issue_id=$ID" > /dev/null || lk "#$N could not be made a sub-issue of #$FIP"
        paste -d ' ' "$W/fbl" "$W/fbi" > "$W/fbp"; for l in $(cat "$W/fbp"); do b=${l%% *}; i=${l#* }; FORMPOST=yes ghc api -X POST "repos/$REPO/issues/$N/dependencies/blocked_by" -F "issue_id=$i" > /dev/null || lk "#$N could not be made blocked by #$b"; done
        for e in $(cat "$W/fla"); do FORMPOST=yes ghc api -X POST "repos/$REPO/issues/$e/dependencies/blocked_by" -F "issue_id=$ID" > /dev/null || lk "#$e could not be made blocked by #$N"; done; fi; fi
    # BL2-3 §6: a first post's parent and list by the team's rules; a ticket the form linked to issue-parent: already is linked once
    [ -n "$A" ] || prparent ticket "$N" "$([ -z "$FP" ] || printf '%s' "$FIP")"
    # B': one edit, the last act on a new ticket; one that fails is said, the ticket on record and never posted twice, and round.sh's label pass sets it
    [ -z "$HTK" ] || if ghc issue edit "$N" -R "$REPO" --add-label "${PFX}dev-$HTK" > /dev/null; then askheld "$N"; else echo "ViD github: ticket #$N is posted, but its label ${PFX}dev-$HTK could not be put on; the next round step does"; fi
    [ -z "${LK:-}" ] || gref "ticket #$N is posted and recorded, but $LK: make each such link by hand on GitHub"
    echo "ViD github: $K1 ticket #$N ($(grep -c . "$W/pl") parts)"; exit 0 ;;

  tw-outside)   # v0.26.10.27.3 (8.1b R1): tw-outside <n>, a published ticket neither open in the round's read nor merged by ViD's
    # records: a merged pull request naming it, found by GitHub's search, is recorded (decide/merged-tickets) and prints `merged <n> <p>`; else
    # its issue read once: CLOSED is withdrawn closed-outside, printing `closed-outside <n>`; OPEN, or a failed read, changes nothing.
    # Call-cost part 8 (§5.5): tw-outside <n>…, several at once, each as one alone, in the order given: the searches batched (osr, OSZ a
    # query, each its own alias with today's search and today's selection) and every state in one query of GQT (gq o); a ticket whose
    # search or state cannot be read is its own refusal, its words on stderr and nothing else for it, the others as today; exit 1 then
    tw; [ $# -ge 1 ] || usage; for N; do case "$N" in ''|*[!0-9]*) usage ;; esac; grep -q "^published $N " .vid/tw/log 2>/dev/null || gref "#$N is no ticket TW published"; done
    printf '%s\n' "$@" | awk '!s[$0]++' > "$W/on"; osr "$W/on" "$W/os"; gq o "$W/on" "$W/oa"; : > "$W/ofm"
    while IFS= read -r N <&3; do
      if awk -F'\t' -v n="$N" '$1 == n { f = 1 } END { exit !f }' "$W/osx"; then echo "the merged pull requests naming #$N could not be searched" >> "$W/ofm"; continue; fi
      P=$(awk -F'\t' -v n="$N" '$1 == "m" && $2 == n { t = $4; if (t !~ /^ticket: #/) next; sub(/^ticket: #/, "", t); sub(/[^0-9].*$/, "", t); if (t == n) { print $3; exit } }' "$W/os")
      if [ -n "$P" ]; then mkdir -p .vid/decide; printf '%s\t%s\n' "$N" "$P" >> .vid/decide/merged-tickets; echo "merged $N $P"; continue; fi
      S=$(awk -F'\t' -v n="$N" '$1 == "O" && $2 == n { print $3; exit }' "$W/oa")
      [ -n "$S" ] || { echo "#$N could not be read" >> "$W/ofm"; continue; }
      [ "$S" = CLOSED ] || continue
      twlog "withdrawn $N decision=closed-outside at=$(now)"; ev "ticket issue=$N state=closed-outside"; echo "closed-outside $N"; done 3< "$W/on"
    [ -s "$W/ofm" ] || exit 0; sed '$d' "$W/ofm" | sed 's/^/ViD github: refused — /' >&2; gref "$(tail -n 1 "$W/ofm")" ;;
  tw-close)   # v0.26.10.12.3 (R7): open ticket <n> withdrawn when writer.sh due owes it, by the change due names; never merged
    # 0.26.10.28.6 (R2): or, owed `withdraw <n> limits=<rows>`, a fix ticket whose rows were all ruled known limits, its comment saying so, `decision=known-limit`
    # GM-2 T6: done on the owner's words (--words), its cause the move's (--cause), never a plan change's; GM-4 K1, F6: in either mode,
    # the words required in GitHub manual alone (GM M16) and optional in GitHub auto, where a withdrawal with none is the round's
    tw; WO=''; WS=''; WC=''; while [ $# -gt 1 ]; do case $1 in --words) WO=$2; WS=1 ;; --cause) WC=$2 ;; *) break ;; esac; shift 2; done
    [ -z "$WS" ] || [ -n "$(printf '%s' "$WO" | tr -d '[:space:]')" ] || manual || WS=''   # GitHub auto: blank words are no words
    ! manual || { [ -n "$WS" ] && [ -n "$(printf '%s' "$WO" | tr -d '[:space:]')" ]; } || gref "in GitHub manual a ticket is withdrawn only on the owner's words (tw-close --words \"<their words>\" <n>) — nothing posted"
    WQ=$(printf '%s' "$WO" | tr '\t\n\r' '   ' | tr '"' "'")
    N=${1:-}; [ $# -eq 1 ] || [ -z "$WS$WC" ] || usage; case "$N" in ''|*[!0-9]*) usage ;; esac; grep -q "^published $N " .vid/tw/log 2>/dev/null || gref "#$N is no ticket TW published"; rhead   # 0.26.10.29.2 (R12)
    # GM-4 K1 (E6, GM M8): in GitHub manual a ticket the team closed on GitHub, not withdrawn, is withdrawn on the owner's words
    # alone: today's closed-outside line with the words, nothing posted and no tw-outside, so the writer owes its rows a new ticket
    if manual; then ! grep -q "^withdrawn $N " .vid/tw/log || gref "#$N is withdrawn already"
      _cs=$(ghc issue view "$N" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))') || gref "#$N could not be read — nothing posted"
      if [ "$(printf '%s\n' "$_cs" | cut -f1)" = CLOSED ]; then twlog "withdrawn $N decision=closed-outside at=$(now) words=\"$WQ\""; echo "ViD github: withdrew ticket #$N (closed on GitHub: nothing posted)"; exit 0; fi; fi
    # a task (the DevAgent communication design §4.3): due owes it nothing, so it is withdrawn at the run manager's word, its rows no row of the plan
    if grep -q "^published $N kind=task " .vid/tw/log; then ! grep -q "^withdrawn $N " .vid/tw/log || gref "#$N is withdrawn already"
      sh "$HERE/writer.sh" gate task > "$W/ck" 2>&1 || { sed 's/^/    /' "$W/ck" >&2; gref "the gate is shut — #$N not withdrawn"; }
      [ "$(ghc issue view "$N" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))' | cut -f1)" = OPEN ] || gref "#$N is not open: a merged or closed ticket is never changed"; oprs "$N" > "$W/opn"
      printf 'vid: withdrawn. Cause: %s. This ticket is not to be merged.\n' "$(printf '%s' "${WC:-the work is no longer needed}" | tr '\t\n' '  ')" > "$W/wd"; tell "$N" "$W/wd" && ghc issue close "$N" -R "$REPO" --reason 'not planned' > /dev/null || gref "#$N could not be withdrawn"
      twlog "withdrawn $N decision=none at=$(now)${WS:+ words=\"$WQ\"}"; echo "ViD github: withdrew ticket #$N"; exit 0; fi
    { sh "$HERE/writer.sh" gate && sh "$HERE/writer.sh" due; } > "$W/ck" 2>&1 || { sed 's/^/    /' "$W/ck" >&2; gref "the gate is shut, or writer.sh due failed — #$N not withdrawn"; }
    PC=$(grep -E "^withdraw $N( |$)" "$W/ck") && [ "$(ghc issue view "$N" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))' | cut -f1)" = OPEN ] || gref "the round owes no withdrawal of #$N, or it is not open: a merged or closed ticket is never changed"; D=$(kv "$PC" decision); LR=$(kv "$PC" limits); KS=$(kv "$PC" kept)
    # 0.26.10.29.2 (R11): its pull requests read fresh and whole first; a known-limit fix ticket a pull request names merges as it is, never withdrawn
    oprs "$N" > "$W/opn"; [ -z "$LR" ] || [ ! -s "$W/opn" ] || gref "a pull request names #$N ($(paste -sd , "$W/opn")): a fix ticket whose rows are all known limits is told (tw-tell) and merges as it is — #$N not withdrawn"
    if [ -n "$WS" ] && [ -z "$LR" ]; then D=''; [ -n "$WC" ] || WC="the owner's withdrawal"; printf 'vid: withdrawn. Cause: %s. This ticket is not to be merged; its tests are planned again.\n' "$(printf '%s' "$WC" | tr '\t\n' '  ')" > "$W/wd"   # GM-2 T6
    elif [ -n "$LR" ]; then D=known-limit; printf 'vid: withdrawn. Its rows %s were ruled known limits or taken out of the plan, so nothing in it is left to build. This ticket is not to be merged.\n' "$(printf '%s' "$LR" | sed 's/,/, /g')" > "$W/wd"
    elif [ -n "$D" ]; then printf 'vid: withdrawn by plan change %s, what %s. This ticket is not to be merged; its rows are planned again.\n' "$D" "$(kv "$PC" what)" > "$W/wd"
    # 0.26.10.29.2 (R11): no plan change behind it (a landing or a ruling took its rows): named as an amendment names its cause
    else { printf 'vid: withdrawn. This ticket is not to be merged; its rows are planned again.\n\n'; sh "$HERE/writer.sh" cause "$N" 2>/dev/null; } > "$W/wd"; fi
    if [ -z "$LR" ]; then
      # 0.26.10.29.2 (R3, R11): its cause, the change's why, and where each row went, on the issue and on each open pull request naming it
      WY=''; [ -z "$D" ] || [ -n "$WS" ] || WY=$(grep "^plan-change .* decision=$D " .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/.* why="\(.*\)" at=[^ ]*$/\1/p')
      { [ -z "$WY" ] || printf '\nWhy: %s\n' "$WY"
        # 0.26.10.29.2 (R11): a big change, its step kept: more than half of its rows gone or replaced
        [ -z "$KS" ] || printf '\nMore than half of the rows it held are gone or replaced, so it is withdrawn rather than amended; the rows step %s keeps go out in a new ticket that names this one.\n' "$KS"
        printf '\nWhere its rows went:\n\n'; sh "$HERE/writer.sh" where "$N"; } >> "$W/wd" 2> "$W/we" || { sed 's/^/    /' "$W/we" >&2; gref "where the rows of #$N went could not be read — #$N not withdrawn"; }; fi
    tell "$N" "$W/wd" && ghc issue close "$N" -R "$REPO" --reason 'not planned' > /dev/null || gref "#$N could not be withdrawn"
    twlog "withdrawn $N decision=${D:-none}${LR:+ rows=$LR}${KS:+ kept=$KS} at=$(now)${WS:+ words=\"$WQ\"}"
    # 0.26.10.29.2 (R3): its rows handed over, so the ticket that next carries any of them names it (writer.sh's `- earlier work:`)
    HR=$(awk -v n="$N" '($1 == "published" || $1 == "amended") && $2 == n { l = $0 } END { print l }' .vid/tw/log | tr ' ' '\n' | sed -n 's/^rows=//p'); [ -n "$LR" ] || hov "$N" "$HR" || twlog "handover $N pr=${OP:--} rows=$HR at=$(now)"
    echo "ViD github: withdrew ticket #$N"; exit 0 ;;
  tw-team-no)   # GM-2 T7: the no to a team change, one comment on the ticket: the test stays as the ticket had it (GM-4 F6: in either mode)
    tw; N=${1:-}; ID=${2:-}; KD=${3:-}; [ $# -eq 3 ] || usage; case "$N" in ''|*[!0-9]*) usage ;; esac
    case "$KD" in added|dropped) ;; *) usage ;; esac; case "$ID" in ''|*[!A-Za-z0-9_-]*) usage ;; esac
    grep -q "^published $N " .vid/tw/log 2>/dev/null && ! grep -q "^withdrawn $N " .vid/tw/log || gref "#$N is no open ticket TW published"; rhead
    if [ "$KD" = added ]; then printf 'vid: %s is not taken into this ticket: it stays out of its tests, as the ticket had it. Build and test the tests the ticket names.\n' "$ID" > "$W/no"
    else printf 'vid: %s stays in this ticket: it is still one of its tests, as the ticket had it. Build and test it.\n' "$ID" > "$W/no"; fi
    ghc issue comment "$N" -R "$REPO" --body-file "$W/no" > /dev/null || gref "the comment on #$N could not be posted"
    twlog "team-no $N $ID $KD at=$(now)"; echo "ViD github: told #$N that $ID stays as the ticket had it"; exit 0 ;;
  tw-tell)   # 0.26.10.29.2 (R11): a fix ticket whose every row is a known limit while a pull request names it, owed `tell <n> limits=<rows>`: not
    # withdrawn, as it merges as it is (0.26.10.28.6 R2), but told, on the issue and each open pull request, its rows named as known limits; `told <n> limits=`
    tw; N=${1:-}; case "$N" in ''|*[!0-9]*) usage ;; esac; grep -q "^published $N " .vid/tw/log 2>/dev/null || gref "#$N is no ticket TW published"; rhead   # 0.26.10.29.2 (R12)
    { sh "$HERE/writer.sh" gate && sh "$HERE/writer.sh" due; } > "$W/ck" 2>&1 || { sed 's/^/    /' "$W/ck" >&2; gref "the gate is shut, or writer.sh due failed — #$N not told"; }
    PC=$(grep -E "^tell $N " "$W/ck") || gref "the round owes #$N no telling"; LR=$(kv "$PC" limits)
    { printf 'vid: amended. Its rows %s were ruled known limits, so nothing in it is left to build; it is not withdrawn, as a pull request names it: it merges as it is.\n\n' "$(printf '%s' "$LR" | sed 's/,/, /g')"
      sh "$HERE/writer.sh" where "$N"; } > "$W/tl" 2> "$W/we" || { sed 's/^/    /' "$W/we" >&2; gref "the rows of #$N could not be read — #$N not told"; }
    tell "$N" "$W/tl" || gref "#$N could not be told"; twlog "told $N limits=$LR at=$(now)"; echo "ViD github: told ticket #$N"; exit 0 ;;
  tw-handovers)   # 0.26.10.29.2 (R3): the handovers of everything writer.sh due owes now (a withdrawal's rows; the rows an amendment
    # takes out of a ticket a pull request names), logged before any ticket is written, so a ticket receiving rows names the ticket they
    # left whatever order the tickets are written in; each once (hov): tw-close and tw-post --amend log none a second time
    # BL-B1 R6 (F-54): tw-handovers [<n>…], with tickets named, writer.sh handovers of those alone and the open tickets holding the rows they gain
    tw; for _a; do case $_a in ''|*[!0-9]*) usage ;; esac; done; rhead; sh "$HERE/writer.sh" handovers "$@" > "$W/hw" 2> "$W/he" || { sed 's/^/    /' "$W/he" >&2; gref 'writer.sh handovers failed — no handover logged'; }   # no gate: it posts nothing, and a shut gate refuses each line in its turn
    while IFS="$(printf '\t')" read -r n k rows; do [ -n "$rows" ] || continue; ! hov "$n" "$rows" || continue; rm -f "$W/opn"; oprs "$n" > "$W/opn"; [ "$k" = w ] || [ -s "$W/opn" ] || continue
      P=$(paste -sd , "$W/opn"); twlog "handover $n pr=${P:--} rows=$rows at=$(now)"; done < "$W/hw"; rm -f "$W/opn"; echo 'ViD github: handovers logged'; exit 0 ;;
  tw-reopen)   # GM-4 K1 (E6): tw-reopen [--words "<w>"] <n>, a published ticket closed on GitHub and not withdrawn, reopened at the owner's word:
    # the issue reopened, then one comment, `vid: reopened at the owner's word`; logged `reopened <n> at=` and, given, ` words=`. Refused, nothing posted,
    # in GitHub manual without the words (GM M16; optional in GitHub auto, K1), for a ticket ViD did not publish or withdrew, and for one not closed.
    # FB-2 A3: an open ticket its dev side left (its newest `DM: left: ` comment with no reopen after it) takes the same one comment, no
    # issue reopen call, logged `reopened <n> at=… open=left`; any other open ticket is still refused
    tw; WO=''; WS=''; while [ $# -gt 1 ]; do case $1 in --words) WO=$2; WS=1 ;; *) break ;; esac; shift 2; done
    [ -n "$(printf '%s' "$WO" | tr -d '[:space:]')" ] || WS=''
    ! manual || [ -n "$WS" ] || gref "in GitHub manual a ticket is reopened only on the owner's words (tw-reopen --words \"<their words>\" <n>) — nothing posted"
    WQ=$(printf '%s' "$WO" | tr '\t\n\r' '   ' | tr '"' "'"); N=${1:-}; [ $# -eq 1 ] || usage; case "$N" in ''|*[!0-9]*) usage ;; esac
    grep -q "^published $N " .vid/tw/log 2>/dev/null && ! grep -q "^withdrawn $N " .vid/tw/log || gref "#$N is no ticket ViD published and has not withdrawn — nothing posted"; rhead
    _cs=$(ghc issue view "$N" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))') || gref "#$N could not be read — nothing posted"
    OL=''; if [ "$(printf '%s\n' "$_cs" | cut -f1)" != CLOSED ]; then
      _lc=$(ghc issue view "$N" -R "$REPO" --json comments --jq '.comments[] | .url + "\t" + (.body | split("\n") | .[0])') || gref "#$N could not be read — nothing posted"
      printf '%s\n' "$_lc" | cut -f2- | awk '/^DM: left: / { l = 1 } $0 == "vid: reopened at the owner'"'"'s word" { l = 0 } END { exit !l }' || gref "#$N is not closed on GitHub, nor left by its dev side: there is nothing to reopen — nothing posted"; OL=1; fi
    printf "vid: reopened at the owner's word\n" > "$W/ro"
    [ -n "$OL" ] || ghc issue reopen "$N" -R "$REPO" > /dev/null || gref "#$N could not be reopened"
    ghc issue comment "$N" -R "$REPO" --body-file "$W/ro" > /dev/null || gref "#$N is reopened, but its comment could not be posted"
    twlog "reopened $N at=$(now)${OL:+ open=left}${WS:+ words=\"$WQ\"}"; echo "ViD github: reopened ticket #$N"; exit 0 ;;
  tw-act)   # GM-4 K1: tw-act amend <n> [--cause "<line>"] [--words "<w>"] | withdraw <n> [--words "<w>"] [--cause "<line>"] | tell <n> |
    # new <writer.sh write's arguments: skeleton | step <S> | fix <key> | reached> [--words "<w>"]: the steps of one ticket act, the
    # one copy tw-hand's actions and the round's owed lines (round.sh due_) run: the write (writer.sh write), a fix or reached ticket's
    # publish warnings (plan.sh warnings of its step, GM-2 T4), and the post (tw-post, tw-close or tw-tell). No lock, export, sync,
    # read, handovers or save of its own: tw-hand and round.sh next make them around it. Exit 0 posted, the post's lines; 1 the post
    # refused or failed; 4 the write refused, nothing posted, the writer's lines on stderr
    tw; AK=${1:-}; [ $# -ge 2 ] || usage; shift; AW=''; AWS=''; AC=''; ACS=''; AS=''
    while [ $# -gt 0 ]; do case $1 in --words) [ $# -ge 2 ] || usage; AW=$2; AWS=1; shift 2 ;; --cause) [ $# -ge 2 ] || usage; AC=$2; ACS=1; shift 2 ;; *) AS="$AS
$1"; shift ;; esac; done
    set -- $AS; aw() { [ -z "$AWS" ] || printf -- '--words\n%s\n' "$AW"; }; ac() { [ -z "$ACS" ] || printf -- '--cause\n%s\n' "$AC"; }
    case $AK in
      amend) [ $# -eq 1 ] || usage; F=$(sh "$HERE/writer.sh" write amend "$1" $(ac) 2> "$W/ae") || { cat "$W/ae" >&2; exit 4; }; F=$(printf '%s\n' "$F" | tail -n 1)
        sh "$0" tw-post --amend "$1" $(aw) "$F"; exit $? ;;
      withdraw) [ $# -eq 1 ] || usage; sh "$0" tw-close $(aw) $(ac) "$1"; exit $? ;;
      tell) [ $# -eq 1 ] && [ -z "$AWS$ACS" ] || usage; sh "$0" tw-tell "$1"; exit $? ;;
      # FP-P3 R3: note <n>, the note writer.sh due owes (GitHub auto): written (writer.sh write note), checked fresh, posted as one comment
      # on the issue and each open pull request naming it, `noted <n> qhash= export= at=` logged and the writing kept as noted-<n>.md
      note) [ $# -eq 1 ] && [ -z "$AWS$ACS" ] || usage; F=$(sh "$HERE/writer.sh" write note "$1" 2> "$W/ae") || { cat "$W/ae" >&2; exit 4; }; F=$(printf '%s\n' "$F" | tail -n 1); rhead
        { sh "$HERE/writer.sh" gate && sh "$HERE/writer.sh" fresh "$F" "$1"; } > "$W/ck" 2>&1 || { sed 's/^/    /' "$W/ck" >&2; gref "the gate is shut, or the note $F is stale — nothing posted"; }
        # FP-P3 R3 (R3.1): a note naming nothing (named=0: only the form changed, as at the upgrade) is posted nowhere, logged and kept alike
        _m=$(sed -n 1p "${F%.md}.meta"); [ "$(kv "$_m" named)" = 0 ] || tell "$1" "$F" || gref "the note on #$1 could not be posted"
        twlog "noted $1 qhash=$(kv "$_m" qhash) export=$(kv "$_m" export) at=$(now)"; put ".vid/tw/out/noted-$1.md" < "${F%.md}.writing" || exit 1
        echo "ViD github: noted ticket #$1"; exit 0 ;;
      # new task <key> [--to <token|-|#n>] [--title "<t>"] (the DevAgent communication design §4.3, §6.4): its DevAgent is --to's (`#n`: the one that holds issue n), else the one that holds the
      # issue it serves (its earliest mark in the round's read, its holder label there, else .vid/decide/holders' newest line), else none (-). While
      # the one unnamed DevAgent is not shown to read messages the task is written and held, a note on that issue, or on the board
      new) [ $# -ge 1 ] && [ -z "$ACS" ] || usage; if [ "$1" = task ]; then TK=${2:-}; [ -n "$TK" ] || usage; shift 2; TT=''; TO=''; TS=$(sed -n 's/^serves: *#\([0-9][0-9]*\)[ \t]*$/\1/p' ".vid/tw/tasks/$TK.md" 2> /dev/null | head -n 1)
          while [ $# -gt 0 ]; do [ $# -ge 2 ] || usage; case $1 in --to) TO=$2 ;; --title) TT=$2 ;; *) usage ;; esac; shift 2; done
          if manual; then TO=-; elif [ -n "$TO" ]; then case $TO in '#'*) TO=$(tkholder "${TO#?}") ;; esac; [ "$TO" = - ] || devagents | cut -f2 | grep -qxF -- "$TO" || gref "no DevAgent $TO in the registry — nothing posted"; else TO=$(tkholder "$TS"); fi
          F=$(sh "$HERE/writer.sh" write task "$TK" --to "$TO" 2> "$W/ae") || { cat "$W/ae" >&2; exit 4; }; F=$(printf '%s\n' "$F" | tail -n 1)
          if ! sh "$HERE/tell.sh" form "$TO"; then if [ -n "$TS" ] && grep -q "^issue	$TS	" .vid/round/read 2> /dev/null; then set -- "$TS"; else set -- board "$TO"; fi
            sh "$HERE/tell.sh" hold "$TK" "$@" > "$W/hl" 2> "$W/he" || { sed 's/^/    /' "$W/he" >&2; gref "$TK waits until its DevAgent reads messages, and it could not be told so — nothing posted"; }; echo "held $TK: it goes out once its DevAgent takes the message that it is coming"; exit 0; fi
          set --; [ -z "$TT" ] || set -- --title "$TT"; sh "$0" tw-post $(aw) "$@" "$F"; exit $?; fi
        F=$(sh "$HERE/writer.sh" write "$@" 2> "$W/ae") || { cat "$W/ae" >&2; exit 4; }; F=$(printf '%s\n' "$F" | tail -n 1)
        case $1 in fix|reached) _fs=$(sed -n 's/^- step: //p' "$F" | head -n 1); [ -z "$_fs" ] || sh "$HERE/plan.sh" warnings "$_fs" 2> /dev/null | grep '^warning' || true ;; esac   # GM-2 T4: a publish's warnings
        sh "$0" tw-post $(aw) "$F"; exit $? ;;
      *) usage ;; esac ;;
  tw-task)   # the DevAgent communication design §4.1: the one entry that issues a task: tw-task --task "<line>" --serves "<#n|stage N|none>"
    # --why <file> --done <file> [--to <token|-|#n>] [--tooling] [--adopts <p>] [--words "<w>"], or tw-task <key>, a task file already there. The file
    # .vid/tw/tasks/t<j>.md made, the next j (each line of --why quoted, each of --done a done-when line), the export and the sync, then tw-act
    # new task. The same work again (the same file; with --adopts, that pull request's task) while its ticket is neither withdrawn nor merged
    # issues none. No lock and no save of its own: its caller's. Its last line: `task <key> #<n>`, or `task <key> held`; in GitHub manual, with no
    # words of the owner's, it is written and held too: nothing is posted until they name the move `task <key>` in theirs (§8)
    tw; TK=''; TX=''; TV=''; TY=''; TD=''; TO=''; TG=''; TA=''; TW=''; TWS=''; case ${1:-} in t[0-9]*) TK=$1; shift ;; esac
    while [ $# -gt 0 ]; do [ "$1" = --tooling ] && { TG=1; shift; continue; }; [ $# -ge 2 ] || usage
      case $1 in --task) TX=$(printf '%s' "$2" | tr '\t\n\r' '   ') ;; --serves) TV=$2 ;; --why) TY=$2 ;; --done) TD=$2 ;; --to) TO=$2 ;; --adopts) TA=${2#\#} ;; --words) TW=$2; TWS=1 ;; *) usage ;; esac; shift 2; done
    if [ -z "$TK" ]; then [ -n "$TX" ] && [ -n "$TV" ] && [ -f "$TY" ] && [ -f "$TD" ] || usage; case $TA in *[!0-9]*) usage ;; esac; mkdir -p .vid/tw/tasks
      { printf 'task: %s\nserves: %s\n' "$TX" "$TV"; [ -z "$TG" ] || echo 'tooling: yes'; [ -z "$TA" ] || echo "adopts: #$TA"; echo 'why:'; tr -d '\r' < "$TY" | sed '/^[[:space:]]*$/d; s/^> \{0,1\}//; s/^/> /'; echo 'done when:'; tr -d '\r' < "$TD" | sed '/^[[:space:]]*$/d; s/^- *//; s/^/- /'; } > "$W/tkf"
      for f in .vid/tw/tasks/t*.md; do [ -f "$f" ] || continue; if [ -n "$TA" ]; then grep -qx "adopts: #$TA" "$f" || continue; else cmp -s "$f" "$W/tkf" || continue; fi
        _k=${f##*/}; _k=${_k%.md}; _n=$(tknum "$_k"); [ -n "$_n" ] || { TK=$_k; continue; }
        ! grep -q "^withdrawn $_n " .vid/tw/log && ! cat .vid/decide/merges .vid/decide/merged-tickets 2> /dev/null | awk -F'\t' -v n="$_n" '(NF >= 4 && $2 == n) || (NF == 2 && $1 == n) { f = 1 } END { exit !f }' || continue; echo "task $_k #$_n"; exit 0; done
      if [ -z "$TK" ]; then TK=t$(( $( { ls .vid/tw/tasks | sed -n 's/^t\([0-9][0-9]*\)\.md$/\1/p'; sed -n 's/^published [0-9]* kind=task key=t\([0-9]*\) .*/\1/p' .vid/tw/log 2> /dev/null; echo 0; } | sort -n | tail -n 1) + 1 )); put ".vid/tw/tasks/$TK.md" < "$W/tkf" || exit 1; fi; fi
    _n=$(tknum "$TK"); [ -z "$_n" ] || { echo "task $TK #$_n"; exit 0; }; ! manual || [ -n "$TWS" ] || { echo "task $TK held"; exit 0; }
    { sh "$0" spec-export && sh "$0" tw-sync; } > "$W/hx" 2>&1 || { sed 's/^/    /' "$W/hx" >&2; gref "the export or the sync failed — $TK not issued"; }
    set --; [ -z "$TO" ] || set -- --to "$TO"; [ -z "$TWS" ] || set -- "$@" --words "$TW"; rc=0; sh "$0" tw-act new task "$TK" "$@" > "$W/ho" 2>&1 || rc=$?; if [ "$rc" != 0 ]; then cat "$W/ho" >&2; exit "$rc"; fi; cat "$W/ho"
    _n=$(tknum "$TK"); if [ -n "$_n" ]; then echo "task $TK #$_n"; else echo "task $TK held"; fi; exit 0 ;;
  tw-publish)   # GM-4 K1 (J1): tw-publish <step> [--words "<w>"] [--title "<t>"], the steps of a step going out, in order: the admission
    # (plan.sh start), the publish's warnings (plan.sh warnings, its `warning …` lines printed), the write (writer.sh write skeleton for
    # the plan's skeleton step, kind: skeleton, else write step <step>), its check, and the post (tw-post). No lock, export or save of
    # its own: tw-hand publish and round.sh next make them around it. In GitHub manual the words are required (GM M16), checked before
    # the admission. Exit 0 posted; 1 refused, nothing posted; 3 held, the admission's lines printed, nothing recorded; 4 admitted,
    # the write refused, nothing posted
    tw; S=${1:-}; case "$S" in ''|-*|*[!A-Za-z0-9._-]*) usage ;; esac; shift; PW=''; PWS=''; PT=''
    while [ $# -gt 0 ]; do case $1 in --words) [ $# -ge 2 ] || usage; PW=$2; PWS=1; shift 2 ;; --title) [ $# -ge 2 ] || usage; PT=$2; shift 2 ;; *) usage ;; esac; done
    ! manual || { [ -n "$PWS" ] && [ -n "$(printf '%s' "$PW" | tr -d '[:space:]')" ]; } || gref "in GitHub manual a ticket goes out only on the owner's words (tw-publish $S --words \"<their words>\") — nothing posted"
    sh "$HERE/plan.sh" start "$S" > "$W/ad" 2>&1 || { cat "$W/ad"; echo "ViD github: held — step $S was not admitted (the admission's lines above); nothing posted" >&2; exit 3; }
    sh "$HERE/plan.sh" warnings "$S" 2> /dev/null | grep '^warning' || true   # J2's lines, as the listing shows them
    SK=$(plan_block | awk -F'|' '/^[ \t]*step[ \t]/ { for (i = 2; i <= NF; i++) { x = $i; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x == "kind: skeleton") { s = $1; sub(/^[ \t]*step[ \t]+/, "", s); gsub(/[ \t]+$/, "", s); print s; exit } } }')
    if [ "$S" = "$SK" ]; then set -- skeleton; else set -- step "$S"; fi
    F=$(sh "$HERE/writer.sh" write "$@" 2> "$W/we") || { sed 's/^/    /' "$W/we" >&2; echo "ViD github: refused — the ticket of $S could not be written; $S is admitted, nothing posted" >&2; exit 4; }
    F=$(printf '%s\n' "$F" | tail -n 1); set --; [ -z "$PWS" ] || set -- --words "$PW"; [ -z "$PT" ] || set -- "$@" --title "$PT"
    sh "$0" tw-post "$@" "$F"; exit $? ;;
  tw-record)   # tw-record <n> <step> --words "<w>", tw-hand record's act (no lock, export or save of its own): the step's
    # admission when it has no ticket on record (plan.sh start, as tw-publish's), the writing ViD would post for it now (writer.sh write,
    # the step's ticket or a follow-up by the writer's own rule; a refusal exit 4, nothing written), #<n>'s body read once and the test
    # ids it names kept (bodyids, as every post keeps them), the writing recorded as .vid/tw/out/issue-<n>.md, and one log line, `published
    # <n> <the meta's first line> taken-over=comments writing=<12 hex> at=<UTC> words="<w>"`, as the take-stock logs a ticket taken over
    # from comments. Nothing posted
    tw; N=${1:-}; S=${2:-}; case "$N" in ''|*[!0-9]*) usage ;; esac; case "$S" in ''|-*|*[!A-Za-z0-9._-]*) usage ;; esac; shift 2
    [ $# -eq 2 ] && [ "$1" = --words ] && [ -n "$(printf '%s' "$2" | tr -d '[:space:]')" ] || usage; RQ=$(printf '%s' "$2" | tr '\t\n\r' '   ' | tr '"' "'")
    manual || gref "tw-record is GitHub manual's — nothing written"; ! grep -qE "^(published|asked) $N |^spec-ticket .* issue=$N " .vid/tw/log 2>/dev/null || gref "#$N is on ViD's record already — nothing written"
    _ro=''; for _n in $(onrec); do [ "$(awk -v n="$_n" '$1 == "published" && $2 == n { for (i = 3; i <= NF; i++) if (index($i, "step=") == 1) { print substr($i, 6); exit } }' .vid/tw/log)" != "$S" ] || _ro=1; done
    if [ -z "$_ro" ]; then sh "$HERE/plan.sh" start "$S" > "$W/ad" 2>&1 || { cat "$W/ad"; echo "ViD github: held — step $S was not admitted (the admission's lines above); nothing recorded" >&2; exit 3; }; fi
    SK=$(plan_block | awk -F'|' '/^[ \t]*step[ \t]/ { for (i = 2; i <= NF; i++) { x = $i; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x == "kind: skeleton") { s = $1; sub(/^[ \t]*step[ \t]+/, "", s); gsub(/[ \t]+$/, "", s); print s; exit } } }')
    if [ "$S" = "$SK" ] && [ -z "$_ro" ]; then set -- skeleton; else set -- step "$S"; fi
    F=$(sh "$HERE/writer.sh" write "$@" 2> "$W/we") || { sed 's/^/    /' "$W/we" >&2; echo "ViD github: refused — the writing of $S could not be made; nothing recorded" >&2; exit 4; }
    F=$(printf '%s\n' "$F" | tail -n 1); [ -f "$F" ] && [ -f "${F%.md}.meta" ] || { echo "ViD github: refused — the writer named no writing of $S; nothing recorded" >&2; exit 4; }
    ghc issue view "$N" -R "$REPO" --json body --jq .body > "$W/rb" || gref "the body of #$N could not be read — nothing recorded"; tr -d '\r' < "$W/rb" > "$W/rbc"
    kv "$(sed -n 1p "${F%.md}.meta")" rows | tr , '\n' | grep -v '^-*$' > "$W/nr" || :
    sed "s/^- number: .*/- number: $N/" "$F" > "$W/t.md"; mkdir -p .vid/tw/out .vid/tw/body; put ".vid/tw/out/issue-$N.md" < "$W/t.md" || exit 1
    bodyids "$W/rbc" "$W/nr" > "$W/rbi"; put ".vid/tw/body/issue-$N" < "$W/rbi" || exit 1
    twlog "published $N $(sed -n 1p "${F%.md}.meta") taken-over=comments writing=$(git hash-object ".vid/tw/out/issue-$N.md" | cut -c1-12) at=$(now) words=\"$RQ\""
    echo "ViD github: #$N recorded as the ticket of $S, taken over from comments: its writing kept, nothing posted"; exit 0 ;;
  tw-hand)   landing_recover   # FP-P2 OW-5: a landing stopped from outside rolled back first, before anything is read (lib.sh)
    # 0.26.10.29.2 (R12): the ticket writer called outside /vid run — tw-hand write <writer.sh write's arguments> | close <n> | tell <n> —
    # does what the run does at its start, in order: the run's lock taken (refused, naming the holder, while another live session holds
    # it), or borrowed when this session holds it (renewed, the restore skipped, left held); the folder brought to the saved records (a
    # restore, or a refusal naming the records not yet saved while they are behind, this call's own lock-taken event apart); the export
    # and the sync; the ticket written and posted, withdrawn or told; the records saved; the lock freed only when this call took it.
    # 0.26.10.29.2 (R12): a borrowed lock needs the folder at the saved head; a take that found this session's own lock keeps it;
    # the round's read is taken afresh; the records are saved only when the act wrote to the log, and only at the saved head
    # GM-4 K1 (J1): the one path of every ticket that goes out — tw-hand publish <step> [--words "<w>"] [--title "<t>"] (tw-publish) |
    # amend <n> [<n>…] [--words "<w>"] [--cause "<line>"] (BL-B1 R6) | withdraw <n> [--words "<w>"] [--cause "<line>"] | reopen <n> [--words "<w>"] (tw-reopen)
    # CALL-COST K17 (part 7): an amend list may hold withdrawals, `--withdraw <n>` in its place, each with its own words and cause, so
    # a team change's reached tickets go out in one pass (team-change.sh): one export, sync, scoped read and handovers, and one save
    # CALL-COST §8.1 (K19, part 7): under VID_MOVE_LOCK (a /vid next move's ticket path, next-move.sh, which renewed the call's lock
    # just before and saves the records just after) the lock is borrowed with no read or renewal, and the records are not saved here
    # | withdraw t<k> --words "<w>" (P9-12, GitHub manual alone: a task not sent, dropped) | fix <key> [--words "<w>"] | reached [--words "<w>"] | task <key> [--to <token|->] [--title "<t>"] [--words "<w>"] (tw-act new task), beside write, close and tell; a number may be written #<n>. In GitHub manual
    # the words are required for each (GM M16; optional in GitHub auto, a reopening's too, K1), checked before the lock is taken: refused, nothing posted, without them. Exit 0 posted;
    # 1 refused; 3 held (the admission's hold, its lines printed). A fix or reached ticket prints its step's publish warnings (GM-2 T4).
    # record <n> <step> --words "<w>", GitHub manual alone: a ticket the owner posted by hand recorded as the step's
    # (tw-record), nothing posted; refused before the lock, nothing written, in GitHub auto, without the words, for an issue on record
    # already, a step the plan does not hold or a closed issue
    tw; K=${1:-}; SJ=''; HW=''; HWS=''; HC=''; HT=''; TS0=$(date -u +%s); AL=''; AK=0; AOK=''; ANO=''; APART=''; AKW=0; TDR=''
    case "$K" in write) [ $# -ge 2 ] || usage ;; close|tell) case "${2:-}" in ''|*[!0-9]*) usage ;; esac ;;
      # BL-B1 R6 (F-54): amend <n> [<n>…], each ticket once, in the order given; --words and --cause go to each ticket named before
      # them that has none yet ($W/aw.<i>, $W/ac.<i>), so `amend 3 5 --words "<w>"` gives both the words and `amend 3 --words "<a>"
      # 5 --words "<b>"` each its own
      amend) shift; AKW=0; while [ $# -gt 0 ]; do case $1 in
            --words|--cause) [ $# -ge 2 ] || usage; _v=$(printf '%s' "$2" | tr '\n\r' '  '); _x=w; [ "$1" = --words ] || _x=c; _j=0
              for _n in $AL; do _j=$((_j + 1)); [ -e "$W/a$_x.$_j" ] || printf '%s' "$_v" > "$W/a$_x.$_j"; done; shift 2 ;;
            # CALL-COST K17: a withdrawal in the list ($W/ak.<i>, AKW their count)
            --withdraw) [ $# -ge 2 ] || usage; _n=${2#\#}; case $_n in ''|*[!0-9]*) usage ;; esac; ! printf '%s\n' "$AL" | grep -qx "$_n" || usage; AL="$AL${AL:+
}$_n"; AK=$((AK + 1)); : > "$W/ak.$AK"; AKW=$((AKW + 1)); shift 2 ;;
            *) _n=${1#\#}; case $_n in ''|*[!0-9]*) usage ;; esac; ! printf '%s\n' "$AL" | grep -qx "$_n" || usage; AL="$AL${AL:+
}$_n"; AK=$((AK + 1)); shift ;;
          esac; done; [ "$AK" -gt 0 ] || usage
        # BL-B1 R6.4: in GitHub manual a ticket given no words (ABL, one a line) is refused alone, in the loop below; all of them so, the call
        _j=0; ABL=''; for _n in $AL; do _j=$((_j + 1)); [ -n "$(tr -d '[:space:]' 2> /dev/null < "$W/aw.$_j")" ] || ! manual || ABL="$ABL${ABL:+
}$_n"; done
        [ "$(printf '%s\n' "$ABL" | grep -c .)" -lt "$AK" ] || gref "in GitHub manual a ticket goes out, changes or reopens only on the owner's words (tw-hand amend $(printf '%s\n' "$ABL" | sed -n 1p) --words \"<their words>\") — nothing posted"
        SJ=$(printf '%s\n' "$AL" | sed -n 1p); set -- amend "$SJ" ;;   # AL, one number a line: this file's IFS is the newline
      publish|withdraw|reopen|fix|reached|task)   # task <key> [--to <token|->] [--title "<t>"] (the DevAgent communication design §4.3)
        HTO=''; if [ "$K" != reached ]; then SJ=${2:-}; SJ=${SJ#\#}; case "$K" in publish|fix|task) case "$SJ" in ''|-*|*[!A-Za-z0-9._-]*) usage ;; esac ;; *) case "$K:$SJ" in withdraw:t[1-9]*) case ${SJ#t} in *[!0-9]*) usage ;; esac; TDR=1 ;; *:|*:*[!0-9]*) usage ;; esac ;; esac; shift 2; else shift; fi
        while [ $# -gt 0 ]; do [ $# -ge 2 ] || usage; case $1 in --words) HW=$(printf '%s' "$2" | tr '\n\r' '  '); HWS=1 ;; --cause) case $K in amend|withdraw) HC=$(printf '%s' "$2" | tr '\n\r' '  ') ;; *) usage ;; esac ;;
            --to) [ "$K" = task ] || usage; HTO=$2 ;; --title) case $K in publish|task) ;; *) usage ;; esac; HT=$(printf '%s' "$2" | tr '\n\r' '  ') ;; *) usage ;; esac; shift 2; done
        [ -n "$(printf '%s' "$HW" | tr -d '[:space:]')" ] || HWS=''
        if [ -z "$HWS" ] && manual; then gref "in GitHub manual a ticket goes out, changes or reopens only on the owner's words (tw-hand $K${SJ:+ $SJ} --words \"<their words>\") — nothing posted"; fi
        [ -z "$TDR" ] || manual || gref "in GitHub auto ViD sends a task itself, so none waits to be dropped — nothing recorded"
        set -- "$K" "$SJ" ;;
      record) SJ=${2:-}; SJ=${SJ#\#}; RS=${3:-}; case "$SJ" in ''|*[!0-9]*) usage ;; esac; case "$RS" in ''|-*|*[!A-Za-z0-9._-]*) usage ;; esac; shift 3
        while [ $# -gt 0 ]; do [ $# -ge 2 ] && [ "$1" = --words ] || usage; HW=$(printf '%s' "$2" | tr '\n\r' '  '); HWS=1; shift 2; done
        [ -n "$(printf '%s' "$HW" | tr -d '[:space:]')" ] || HWS=''
        manual || gref "tw-hand record is GitHub manual's: in GitHub auto ViD posts every ticket itself — nothing written"
        [ -n "$HWS" ] || gref "in GitHub manual a ticket is recorded only on the owner's words (tw-hand record $SJ $RS --words \"<their words>\") — nothing written"
        ! grep -qE "^(published|asked) $SJ |^spec-ticket .* issue=$SJ " .vid/tw/log 2>/dev/null || gref "#$SJ is on ViD's record already — nothing written"
        plan_block | awk -v s="$RS" '/^[ \t]*step[ \t]/ { x = $2; sub(/[|].*/, "", x); if (x == s) f = 1 } END { exit !f }' || gref "$RS is no step of the plan — nothing written"
        _rst=$(ghc issue view "$SJ" -R "$REPO" --json state --jq .state) || gref "#$SJ could not be read — nothing written"
        [ "$_rst" = OPEN ] || gref "#$SJ is closed: only an open issue is recorded as a ticket — nothing written"
        set -- record "$SJ" ;;
      *) usage ;; esac
    hw() { [ -z "$HWS" ] || printf -- '--words\n%s\n' "$HW"; }; hc() { [ -z "$HC" ] || printf -- '--cause\n%s\n' "$HC"; }
    AKA=$((AK - AKW)); case $K in amend) [ "$AKA" = 0 ] || took say amend "$AKA" ;; publish|fix|reached|task) took say publish 1 ;; esac   # BL-B1 R7: first, what it should take (lib.sh took)
    stloc; SU=$(rurl "$ST") || gref "no access to $ST"
    # CALL-COST §8.1 (K19): a /vid next move's ticket path (VID_MOVE_LOCK, in a call) borrows the lock the move renewed just before
    ML=''; [ -z "${VID_MOVE_LOCK:-}" ] || [ "${VID_CALLER:-}" != next ] || ML=1; LO=''; LS=''
    [ -n "$ML" ] || { LL=$(gn git ls-remote "$SU" refs/heads/vid-state/lock 2>/dev/null) || gref 'the lock could not be read'; LO=$(printf '%s' "$LL" | cut -f1); }
    if [ -n "$LO" ]; then git init -q "$W/hl"; gn git -C "$W/hl" fetch -q "$SU" refs/heads/vid-state/lock && LS=$(git -C "$W/hl" show FETCH_HEAD:lock | sed -n 's/^session: //p') || gref 'the lock could not be read'; fi
    HM=${CLAUDE_CODE_SESSION_ID:-$(cat .vid/lock-session 2>/dev/null)}; FR=''; HS=''
    hfail() { [ -z "$FR" ] || sh "$0" lock-free > "$W/lf" 2>&1 || echo "ViD github: the lock this call took could not be freed: $(tail -n 1 "$W/lf")" >&2; gref "$1"; }
    BR=''; if [ -n "$ML" ]; then BR=1
    elif [ -n "$LO" ] && [ -n "$HM" ] && [ "$LS" = "$HM" ]; then sh "$0" lock-renew > "$W/hk" 2>&1 || { sed 's/^/    /' "$W/hk" >&2; gref "the run's lock could not be renewed — nothing written"; }; BR=1
    else HS=${CLAUDE_CODE_SESSION_ID:-hand-$$-$(date +%s)}; sh "$0" lock-take "$HS" > "$W/hk" 2>&1 || { sed 's/^/    /' "$W/hk" >&2; gref "the run's lock is another live session's — nothing written"; }
      # freed at the end only when this take found no holder, or a cold one: a lock this session already held (taken since the read) stays
      FM=$(grep "^lock-taken session=$HS " .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/.* from=\([^ ]*\).*/\1/p'); if [ "$FM" = "$HS" ]; then BR=1; else FR=1; fi; fi
    SA=$(cat .vid/state-at 2>/dev/null || true); T0=$(rhd) || hfail 'the saved records could not be read — nothing written'
    # 0.26.10.29.2 (R12): a borrowed lock skips the restore, so its folder must be at the saved head already
    [ -z "$BR" ] || [ "$T0" = "$SA" ] || [ -z "$T0$SA" ] || hfail "this folder's records are not the saved records' head (${T0:-none}) while this session holds the run's lock: nothing is restored under a run — nothing written"
    if [ -z "$BR" ]; then
      if [ -n "$T0" ] && [ "$T0" != "$SA" ]; then
        # the records here against the last save this folder knows (its state-at, else the saved head): any that differ would be lost
        git init -q "$W/hr" && gn git -C "$W/hr" fetch -q "$SU" refs/heads/vid-state/records || hfail 'the saved records could not be read — nothing written'
        B0=$T0; [ -z "$SA" ] || ! git -C "$W/hr" cat-file -e "$SA^{commit}" 2>/dev/null || B0=$SA; mkdir -p "$W/hb" "$W/hc/results"
        git -C "$W/hr" archive "$B0" | tar -x -C "$W/hb" || hfail 'the saved records could not be read — nothing written'; rm -f "$W/hb/home.head" "$W/hb/home.bundle"
        for f in RUN-STATE.md budget metrics-events decide tw plans plan next tell VID-FINDINGS.md design design-delta; do [ ! -e ".vid/$f" ] || cp -R ".vid/$f" "$W/hc/$f"; done; rm -rf "$W/hc"/decide/tmp.*; cp .vid/results/*.txt "$W/hc/results/" 2>/dev/null || true
        [ ! -f "$W/hc/metrics-events" ] || { awk -v s="lock-taken session=$HS " 'index($0, s) == 1 { k = NR } { a[NR] = $0 } END { for (i = 1; i <= NR; i++) if (i != k) print a[i] }' "$W/hc/metrics-events" > "$W/hm" && cat "$W/hm" > "$W/hc/metrics-events"; }
        nofirst "$W/hb" && nofirst "$W/hc" || hfail 'the drafts of the Slack replies could not be read — nothing written'   # both sides: the last save may be of before nofirst
        find "$W/hb" "$W/hc" -mindepth 1 -depth -type d -empty -exec rmdir {} \; 2>/dev/null || true   # git keeps no empty folder
        diff -rq "$W/hb" "$W/hc" 2>/dev/null | awk -v B="$W/hb" -v C="$W/hc" '{ if ($1 == "Files") p = $2; else { p = substr($0, 9); i = index(p, ": "); p = substr(p, 1, i - 1) "/" substr(p, i + 2) }
          if (index(p, B) == 1) p = substr(p, length(B) + 1); else if (index(p, C) == 1) p = substr(p, length(C) + 1); sub(/^\/+/, "", p); print ".vid/" p }' > "$W/hd"
        [ ! -s "$W/hd" ] || hfail "this folder holds records not yet saved while the saved ones are newer: $(paste -sd ' ' "$W/hd"). A save from here would replace the newer ones, and a restore drops these: keep what you need of them elsewhere, then restore (sh checks/github.sh state-restore) — nothing written"
        sh "$0" state-restore > "$W/hs" 2>&1 || { sed 's/^/    /' "$W/hs" >&2; hfail 'the saved records could not be restored — nothing written'; }; fi; fi
    # the export, the sync and (0.26.10.29.2) the round's read of the pull requests, fresh, so the writer owes what GitHub holds now
    # GM-4 F3: the read through round.sh read, the one entry that writes .vid/round/read
    # CALL-COST §5.3 (part 2): inside a /vid next call (its read made), the read scoped: the pull-request lists afresh and the tickets this
    # act touches (an amendment's, a withdrawal's or a reopening's, and any published one the call's read holds no line of), merged into
    # the call's read (round-read's rscope); a direct call reads whole
    RT=''; if [ "${VID_CALLER:-}" = next ]; then case $K in amend) RT=$(printf '%s\n' "$AL" | paste -sd ' ' -) ;; withdraw|reopen) RT=$SJ ;; esac; RT=${RT:--}; fi
    # P9-12 (docs/specs/R12-SMALL-SPEC.md): withdraw t<k>, a task written and never sent, dropped at the owner's word: one line in the log, nothing posted
    # and nothing read; its file stays, so its number is not used again and the move `task` can still send it
    if [ -n "$TDR" ]; then _n=$(tknum "$SJ"); [ -z "$_n" ] || hfail "the task $SJ was sent, as #$_n: withdraw #$_n takes it back — nothing recorded"; [ -f ".vid/tw/tasks/$SJ.md" ] || hfail "there is no task $SJ — nothing recorded"
      ! cat .vid/decide/queue/own-*/task 2>/dev/null | grep -qxF "$SJ" || hfail "the task $SJ puts back what the owner said no to, and the end waits for it: the move task $SJ sends it — nothing recorded"
      ! grep -q "^task-dropped $SJ " .vid/tw/log 2>/dev/null || hfail "the task $SJ is dropped already — nothing recorded"; twlog "task-dropped $SJ words=\"$(printf '%s' "$HW" | tr '"' "'")\" at=$(now)"
      [ -n "$ML" ] || sh "$0" state-save > "$W/hv" 2>&1 || { sed 's/^/    /' "$W/hv" >&2; hfail "the task $SJ is dropped, but the records could not be saved: run sh checks/github.sh state-save before anything else"; }
      [ -z "$FR" ] || sh "$0" lock-free > "$W/lf" 2>&1 || gref "dropped and saved, but the lock this call took could not be freed: $(tail -n 1 "$W/lf")"; echo "ViD github: the task $SJ dropped, never sent, in the owner's words"; exit 0; fi
    { sh "$0" spec-export && sh "$0" tw-sync && ( if [ -n "$RT" ]; then VID_READ_TICKETS=$RT; export VID_READ_TICKETS; else unset VID_READ_TICKETS; fi; VID_CALLER=${VID_CALLER:-hand}; export VID_CALLER; sh "$HERE/round.sh" read ); } > "$W/hx" 2>&1 || { sed 's/^/    /' "$W/hx" >&2; hfail 'the export, the sync or the read failed — nothing written'; }
    # FP-P1 F-36: the words of the post in progress, handed by replan.sh's apply (VID_PROG_NOW), written again once the inner read's
    # closing part has dropped them, and before the post, so they stand for the whole post
    [ -z "${VID_PROG_NOW:-}" ] || prog now "$VID_PROG_NOW"
    # GM-4 K13, S0: tw-hand publishes no folder (a direct call sends what it was asked for alone). In GitHub manual with one repository
    # a ticket quotes the folder, so an act that writes one (publish, amend, fix, reached, write) is refused, nothing posted, while the
    # code repository has a main and no spec-published line names the export, its folder and its stamp; withdraw, close, tell and
    # reopen quote none. GitHub auto's tickets quote the spec repository
    case $K in publish|amend|fix|reached|task|write) if manual && [ "$(twkey layout)" = one ] && { [ "$K" != amend ] || [ "$AKA" != 0 ]; }; then
      _xm=$(awk '$1 == "sync" { for (i = 2; i <= NF; i++) if (index($i, "main=") == 1) m = substr($i, 6) } END { print m }' .vid/tw/log 2>/dev/null)
      _xe=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log 2>/dev/null)
      case $_xm in ''|none|absent) ;; *) spdone "$_xe" || hfail "the spec at the export ${_xe:-none} is not in the code repository's folder $SP yet, and the ticket would quote it there: publish it first with /vid:vid-spec-publish — nothing posted" ;; esac; fi ;; esac
    NL=$(grep -c . .vid/tw/log 2>/dev/null || true)
    sh "$0" tw-handovers $( [ "$K" != amend ] || printf '%s\n' "$AL" | grep -vxF -e "${ABL:-.}" ) > "$W/hx" 2>&1 || { sed 's/^/    /' "$W/hx" >&2; hfail 'the handovers could not be logged — nothing written'; }   # 0.26.10.29.2 (R3): before any ticket is written; BL-B1 R6: an amendment's, of its tickets alone
    TA0=$(date -u +%s)
    # GM-4 K1: every act but publish and reopen is tw-act's steps, the round's own; a write it refuses (4) posts nothing
    rc=0; case $K in
      write) shift; if [ "$1" = amend ]; then _n=$2; shift 2; sh "$0" tw-act amend "$_n" "$@" > "$W/ho" 2>&1 || rc=$?; else sh "$0" tw-act new "$@" > "$W/ho" 2>&1 || rc=$?; fi ;;
      close) sh "$0" tw-act withdraw "$2" > "$W/ho" 2>&1 || rc=$? ;;
      tell) sh "$0" tw-act tell "$2" > "$W/ho" 2>&1 || rc=$? ;;
      publish) if [ -n "$HT" ]; then sh "$0" tw-publish "$SJ" $(hw) --title "$HT" > "$W/ho" 2>&1 || rc=$?; else sh "$0" tw-publish "$SJ" $(hw) > "$W/ho" 2>&1 || rc=$?; fi ;;
      # BL-B1 R6: each named ticket in turn, its own words and cause, its progress line VID_PROG_EACH's i-th; one refused refuses alone
      amend) : > "$W/ho"; : > "$W/atk"; _j=0; for _n in $AL; do _j=$((_j + 1)); [ -z "${VID_PROG_EACH:-}" ] || prog now "$(printf '%s\n' "$VID_PROG_EACH" | sed -n "${_j}p")"
          if [ -n "$ABL" ] && printf '%s\n' "$ABL" | grep -qx "$_n"; then ANO="$ANO $_n"; rc=1   # BL-B1 R6.4: refused alone, nothing posted to it
            echo "ViD github: #$_n not amended: in GitHub manual a ticket changes only on the owner's words (tw-hand amend $_n --words \"<their words>\") — nothing posted to it" >> "$W/ho"; continue; fi
          set --; [ ! -s "$W/ac.$_j" ] || set -- --cause "$(cat "$W/ac.$_j")"; [ -z "$(tr -d '[:space:]' 2> /dev/null < "$W/aw.$_j")" ] || set -- "$@" --words "$(cat "$W/aw.$_j")"
          _ak=amend; _ad=amended; [ ! -e "$W/ak.$_j" ] || { _ak=withdraw; _ad=withdrawn; }   # CALL-COST K17: a withdrawal of the list
          _a0=$(date -u +%s); _r=0; sh "$0" tw-act "$_ak" "$_n" "$@" > "$W/ho.$_j" 2>&1 || _r=$?; cat "$W/ho.$_j" >> "$W/ho"
          if [ "$_r" = 0 ]; then AOK="$AOK $_n"; [ "$_ak" != amend ] || echo $(( $(date -u +%s) - _a0 )) >> "$W/atk"
          else ANO="$ANO $_n"; rc=$_r; [ "$AK" = 1 ] || echo "ViD github: #$_n not $_ad: $(grep -v '^[[:space:]]*$' "$W/ho.$_j" | tail -n 1)" >> "$W/ho"; fi; done
        if [ "$AK" -gt 1 ] && [ -n "$ANO" ]; then rc=1; [ -z "$AOK" ] || APART=1; fi ;;
      withdraw) sh "$0" tw-act withdraw "$SJ" $(hw) $(hc) > "$W/ho" 2>&1 || rc=$? ;;
      reopen) sh "$0" tw-reopen $(hw) "$SJ" > "$W/ho" 2>&1 || rc=$? ;;
      fix) sh "$0" tw-act new fix "$SJ" $(hw) > "$W/ho" 2>&1 || rc=$? ;;
      reached) sh "$0" tw-act new reached $(hw) > "$W/ho" 2>&1 || rc=$? ;;
      task) set --; [ -z "$HTO" ] || set -- --to "$HTO"; [ -z "$HT" ] || set -- "$@" --title "$HT"; sh "$0" tw-act new task "$SJ" "$@" $(hw) > "$W/ho" 2>&1 || rc=$? ;;
      record) sh "$0" tw-record "$SJ" "$RS" $(hw) > "$W/ho" 2>&1 || rc=$? ;;
    esac
    [ "$K" != record ] || [ "$rc" != 4 ] || { sed 's/^/    /' "$W/ho" >&2; hfail "#$SJ could not be recorded: the writing of $RS was refused (the lines above) — nothing written"; }
    [ "$K" = publish ] || [ "$rc" != 4 ] || { sed 's/^/    /' "$W/ho" >&2; hfail 'the ticket could not be written — nothing posted'; }
    # GM-4 K1: a publish the admission held records nothing: its lines printed, the lock this call took freed, exit 3. One admitted whose
    # write was refused (tw-publish's 4) posted nothing, but its admission is recorded: saved below, then refused
    if [ "$rc" = 3 ]; then cat "$W/ho"; [ -z "$FR" ] || sh "$0" lock-free > "$W/lf" 2>&1 || echo "ViD github: the lock this call took could not be freed: $(tail -n 1 "$W/lf")" >&2; exit 3; fi
    AD=''; [ "$rc" != 4 ] || AD=1
    # 0.26.10.29.2 (R12): saved only when the act wrote to the log, and only from a folder at the saved head. An act that
    # failed with nothing in the log may still have changed the issue, and the message says so; FP-P2 REC-1: the save itself refuses
    # when the saved head is not this folder's state-at, or the lock another session's, so the check and the save are one step
    if [ "$rc" != 0 ] && [ -z "$AD" ] && [ "$(grep -c . .vid/tw/log 2>/dev/null || true)" = "$NL" ]; then sed 's/^/    /' "$W/ho" >&2; hfail 'nothing was recorded and nothing saved; if the act failed part way (the lines above say where), the issue may already be changed on GitHub'; fi
    # BL-B1 R7: the time each post took, kept before the save: an amendment's own time and its share of the call's preparation; a new ticket's whole call
    case $K in amend) _p=$(( (TA0 - TS0) / AK )); while read -r _s; do took add amend $((_s + _p)); done < "$W/atk" ;; publish|fix|reached|task) [ "$rc" != 0 ] || took add publish $(( $(date -u +%s) - TS0 )) ;; esac
    # CALL-COST §8.1 (K19): a /vid next move's ticket path leaves the save to the move (next-move.sh saves once the move ends)
    [ -n "$ML" ] || sh "$0" state-save > "$W/hv" 2>&1 || { cat "$W/ho"; sed 's/^/    /' "$W/hv" >&2
      if grep -q 'nothing is saved over its records' "$W/hv"; then hfail 'posted, but another folder saved meanwhile: nothing is saved over its records, and the post is in this folder alone'; fi
      hfail 'the records could not be saved: run sh checks/github.sh state-save before anything else'; }
    [ -z "$AD" ] || { sed 's/^/    /' "$W/ho" >&2; hfail "step $SJ is admitted and saved, but its ticket could not be written (the lines above) — nothing posted"; }
    [ -z "$APART" ] || { sed 's/^/    /' "$W/ho" >&2; hfail "amended and saved:$AOK; not amended:$ANO (the lines above say why)"; }   # BL-B1 R6
    [ "$rc" = 0 ] || { sed 's/^/    /' "$W/ho" >&2; hfail 'the act failed part way (the lines above say where); what it recorded is saved'; }; cat "$W/ho"
    if [ -n "$FR" ]; then sh "$0" lock-free > "$W/lf" 2>&1 || gref "posted and saved, but the lock this call took could not be freed: $(tail -n 1 "$W/lf")"; echo 'ViD github: the records saved; the lock freed'
    elif [ -n "$ML" ]; then echo "ViD github: the run's lock kept; the move saves the records"
    else echo "ViD github: the records saved; the run's lock kept"; fi; exit 0 ;;

  state-setup)   # GM-1 S2 (M15): ViD's own private state repository, state-repo:, made private when missing, or checked private; never repo: or spec-repo: (FB-3 B2: xlocal, the old spec repository may be it)
    tw; STATE=$(twkey state-repo); [ -n "$STATE" ] || gref ".vid/tw/settings names no state-repo: <owner>/<name>"
    case "$STATE" in */*/*|/*|*/|*[!A-Za-z0-9._/-]*) gref "state-repo: '$STATE' is not <owner>/<name>" ;; */*) ;; *) gref "state-repo: '$STATE' is not <owner>/<name>" ;; esac
    _lc() { printf %s "$1" | tr 'A-Z' 'a-z'; }   # GitHub's names ignore case
    [ "$(_lc "$STATE")" != "$(_lc "$REPO")" ] && { xlocal || [ "$(_lc "$STATE")" != "$(_lc "$SPEC")" ]; } || gref "state-repo: names the code or the spec repository ($STATE): ViD's records go to a repository of their own"
    ! xlocal || { [ "$(_lc "$STATE")" != "$(_lc "$SPEC")" ] && ! awk -v v="$(_lc "$STATE")" 'index($0, "setup-answered key=spec-repo value=\"") == 1 { x = substr($0, 37); sub(/".*/, "", x); if (tolower(x) == v) f = 1 } END { exit !f }' .vid/plan/setup 2>/dev/null; } || OTHR=no   # FB-3 B2: the project's own old spec repository
    # RECORDS-REPO §2: a folder that never saved, and a name the project has not used yet: no new place beside records at the old one (none with one repository in GitHub manual, which has no spec repository to read, FB-3 B2)
    if [ ! -f .vid/state-at ] && [ -n "$SPEC" ] && ! xlocal && [ "$(_lc "$STATE")" != "$(_lc "$SPEC")" ]; then oldrec "$SPEC"
      if [ -n "$OLDM" ]; then [ "$(_lc "$OLDM")" = "$(_lc "$STATE")" ] || gref "$(mvsay "$OLDM")"
      elif [ -n "$OLDR" ]; then gref "this project's records are in $SPEC already: they are moved to $STATE, never begun again there (sh checks/github.sh state-move $STATE --words \"<their words>\")"; fi; fi
    rc=0; mkrepo state-repo "$STATE" || rc=$?   # FB-2 A1
    [ "$rc" != 2 ] || gref "$STATE exists and is not private: ViD's records go only to a private repository; make it private, or name another"
    [ "$rc" = 0 ] || gref "the state repository $STATE could not be made"
    if [ "$MKD" = created ]; then echo "ViD github: the state repository $STATE made, private"; else echo "ViD github: the state repository $STATE exists (private)"; fi; exit 0 ;;

  records-old)   # RECORDS-REPO §2: whether the old place, the spec repository, holds this project's records or lock: `saved` or `none`, read only
    tw; oldrec "$SPEC"; echo "$([ -n "$OLDR" ] && echo saved || echo none)"; exit 0 ;;

  records-place)   # RECORDS-REPO R1: a project approved before its records had a repository of their own: who can open the spec repository they are in, one line, read only
    tw; COLREAD=yes ghc api "repos/$SPEC/collaborators?per_page=100" --paginate --jq '.[].login' > "$W/co" 2>/dev/null || : > "$W/co"
    EX=$(git config --get vid.copy 2>/dev/null || true); case $EX in */*) ;; *) EX=$REPO-vid-state ;; esac
    if [ -s "$W/co" ]; then WH="which $(awk '{ n++; if (n <= 10) o = o (n > 1 ? ", " : "") $1 } END { print n (n == 1 ? " account" : " accounts") " can open: " o (n > 10 ? " and " n - 10 " more" : "") }' "$W/co")"; else WH='which everyone who can open that repository can read'; fi
    echo "ViD's private records (your words, the plan, notes on people) are in the spec repository $SPEC, $WH. To move them, name a private repository for them (for example $EX): ViD makes it, moves the records there, and then removes their branch from $SPEC."; exit 0 ;;

  code-setup)   # FB-2 A1: repo:, the code repository, made private and empty when missing, or used as it is
    tw; case "$REPO" in */*/*|/*|*/|*[!A-Za-z0-9._/-]*) gref "repo: '$REPO' is not <owner>/<name>" ;; */*) ;; *) gref "repo: '$REPO' is not <owner>/<name>" ;; esac
    mkrepo repo "$REPO" || gref "the code repository $REPO could not be made"
    if [ "$MKD" = created ]; then echo "ViD github: the code repository $REPO made, private and empty"; else echo "ViD github: the code repository $REPO exists"; fi; exit 0 ;;

  ticket-writing)   # GM-1 S2: ticket-writing <n> <file>, read only: issue n's newest writing, the parts of its newest `writing <hash>` not
    # marked replaced, in their order (part 1 in the body when the body opens with its line, else in a comment), joined into <file>
    # without their two header lines and their trailing blank lines; a section line (`## `) a part opens is given the one blank line
    # before it that a part's end loses.
    # Prints `writing <n> <hash> <body|comments> <parts>`, or `incomplete <n> <why>` and writes nothing
    tw; N=${1:-}; O=${2:-}; case "$N" in ''|*[!0-9]*) usage ;; esac; [ -n "$O" ] || usage
    ghc issue view "$N" -R "$REPO" --json body --jq .body > "$W/b0" || gref "#$N could not be read"; tr -d '\r' < "$W/b0" > "$W/b"
    ghc issue view "$N" -R "$REPO" --json comments --jq '.comments[] | .url + "\t" + (.body | split("\n") | .[0])' > "$W/c0" || gref "the comments of #$N could not be read"; tr -d '\r' < "$W/c0" > "$W/ch"
    PH='function ph(t, n,   x, k, m, h) { if (t !~ ("^Ticket #" n ", part [0-9]+ of [0-9]+, writing [0-9a-f]+[.]$")) return ""; x = t; sub(/^Ticket #[0-9]+, part /, "", x); k = x; sub(/ .*/, "", k)
      sub(/^[0-9]+ of /, "", x); m = x; sub(/,.*/, "", m); h = x; sub(/.*writing /, "", h); sub(/[.]$/, "", h); return k " " m " " h }'
    { head -n 1 "$W/b" | awk -v n="$N" "$PH"' { p = ph($0, n); if (p != "") print "b " p }'; awk -F'\t' -v n="$N" "$PH"' { p = ph($2, n); if (p != "") print NR - 1 " " p }' "$W/ch"; } > "$W/pl"
    HW=$(awk '$1 != "b" { h = $4 } END { print h }' "$W/pl"); [ -n "$HW" ] || HW=$(awk '$1 == "b" { print $4 }' "$W/pl")
    [ -n "$HW" ] || { echo "incomplete $N no part of a writing in its body or comments"; exit 0; }
    M=$(awk -v h="$HW" '$4 == h { m = $3 } END { print m }' "$W/pl"); SRC=comments; : > "$W/j"; : > "$W/jr"; : > "$W/jo"; k=1
    while [ "$k" -le "$M" ]; do
      w=$(awk -v h="$HW" -v k="$k" '$4 == h && $2 == k { w = $1 } END { print w }' "$W/pl"); [ -n "$w" ] || { echo "incomplete $N part $k of $M of writing $HW is missing"; exit 0; }
      if [ "$w" = b ]; then cp "$W/b" "$W/pt"; SRC=body; else ghc issue view "$N" -R "$REPO" --json comments --jq ".comments[$w].body" > "$W/p0" || gref "a comment of #$N could not be read"; tr -d '\r' < "$W/p0" > "$W/pt"; fi
      awk 'NR > 2 { L[++n] = $0 } END { while (n > 0 && L[n] == "") n--; for (i = 1; i <= n; i++) print L[i] }' "$W/pt" > "$W/pb"   # its trailing blank lines dropped, as GitHub may trim them
      { [ "$k" = 1 ] || ! head -n 1 "$W/pb" | grep -q '^## ' || [ -z "$(tail -n 1 "$W/j")" ] || echo; cat "$W/pb"; } >> "$W/j"
      awk 'NR > 2' "$W/pt" >> "$W/jr"; awk 'NR > 2 { L[++n] = $0 } END { if (n > 0 && L[n] == "") n--; for (i = 1; i <= n; i++) print L[i] }' "$W/pt" >> "$W/jo"; k=$((k + 1)); done
    # three joins, each a way GitHub may give a part back (trimmed, kept whole, or kept with --jq's newline); the one that
    # hashes to the writing's own hash is its text; with none (a body the team edited), the trimmed join, as it stands
    for v in j jr jo; do [ "$(git hash-object "$W/$v" | cut -c1-12)" != "$HW" ] || { cp "$W/$v" "$W/j"; break; }; done
    put "$O" < "$W/j" || exit 1; echo "writing $N $HW $SRC $M"; exit 0 ;;

  tickets)   # GM-3 S1: tickets [<folder>], read only: every issue of the code repository labelled <prefix>ticket, open or closed, and
    # (FB-3 C3) each ticket on ViD's record (lib.sh onrec) whatever its labels, in issue order; one on record GitHub has no issue of is
    # `not-found <n> <why>`, kept on record, and any other failed read refuses;
    # one line each: `ticket <n> <open|closed> <step>` (a task, `task <n> <open|closed>`), the step from its newest writing's header as ticket-writing joins it, or
    # `not-taken-over <n> <why>` (`no header` for a writing whose header names no step; ticket-writing's words when there is no whole
    # writing). A list as long as its limit (VID_TICKETS_LIMIT, 1000) is read again with the limit doubled, up to a cap
    # (VID_TICKETS_CAP, 10000); one as long as the cap may be cut, and is the one line `cut <cap> <why>`: never a whole list. With <folder>, each issue's ticket-writing line is kept there as <n>.line and its writing as <n>.md, so a caller
    # reads each ticket once
    tw; K=${1:-}; [ -z "$K" ] || [ -d "$K" ] || usage; L=${VID_TICKETS_LIMIT:-1000}; CP=${VID_TICKETS_CAP:-10000}; [ "$L" -le "$CP" ] || L=$CP
    while :; do ghc issue list -R "$REPO" --label "${PFX}ticket" --state all --limit "$L" --json number,state --jq '.[] | [.number, .state] | @tsv' > "$W/tl" || gref "the issues labelled ${PFX}ticket could not be read"
      [ "$(grep -c . "$W/tl")" -ge "$L" ] || break; [ "$L" -lt "$CP" ] || { echo "cut $CP $CP or more issues are labelled ${PFX}ticket, the most read at once: the list may be cut"; exit 0; }
      L=$((L * 2)); [ "$L" -le "$CP" ] || L=$CP; done
    tr -d '\r' < "$W/tl" | awk -F'\t' 'NF { print $1 "\t" tolower($2) }' > "$W/tn"
    for n in $(onrec); do ! grep -q "^$n	" "$W/tn" || continue   # FB-3 C3: on record, its label gone or never there
      if ghc issue view "$n" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))' > "$W/st" 2> "$W/e"; then printf '%s\t%s\n' "$n" "$(cut -f1 "$W/st" | tr -d '\r' | tr 'A-Z' 'a-z')" >> "$W/tn"
      elif grep -qi 'could not resolve to an issue' "$W/e"; then echo "not-found $n on record in .vid/tw/log, and the code repository has no issue of that number (deleted, or moved): kept on record"
      else sed 's/^/    /' "$W/e" >&2; gref "#$n could not be read"; fi; done
    sort -n "$W/tn" -o "$W/tn"
    pni=0; while IFS='	' read -r n s; do case "$n" in ''|*[!0-9]*) gref "the issue list gave '$n', no issue number" ;; esac
      pni=$((pni + 1)); prog now "ticket $pni of $(grep -c . "$W/tn" | tr -d ' ')"   # FB-3 D2
      sh "$0" ticket-writing "$n" "$W/tw.md" > "$W/tw.line" 2> "$W/e" || { sed 's/^/    /' "$W/e" >&2; gref "#$n could not be read"; }
      [ -z "$K" ] || { cp "$W/tw.line" "$K/$n.line"; [ ! -f "$W/tw.md" ] || cp "$W/tw.md" "$K/$n.md"; } || gref "#$n could not be kept in $K"
      if [ "$(cut -d' ' -f1 "$W/tw.line")" != writing ]; then echo "not-taken-over $n $(cut -d' ' -f3- "$W/tw.line")"
      elif awk '/^## / { h = (substr($0, 4) == "Header"); next } h && $0 == "- kind: task" { f = 1 } END { exit !f }' "$W/tw.md"; then echo "task $n $s"   # no step's ticket (the DevAgent communication design §4.3)
      else st=$(awk '/^## / { h = (substr($0, 4) == "Header"); next } h && index($0, "- step: ") == 1 { print substr($0, 9); exit }' "$W/tw.md")
        if [ -n "$st" ]; then echo "ticket $n $s $st"; else echo "not-taken-over $n no header"; fi; fi; rm -f "$W/tw.md"
    done < "$W/tn"; exit 0 ;;

  ticket-decided)   # FB-3 E1: ticket-decided <n>, read only, one view of the issue: `<open|closed>\t<commit>\t<author>\t<date>`, its state and
    # its newest comment whose first line is `vid: decision <commit>` and whose second is `ticket: accepted`, `-` each with none; an issue
    # GitHub does not have is `not-found\t-\t-\t-`, and any other failed read refuses
    tw; N=${1:-}; case "$N" in ''|*[!0-9]*) usage ;; esac
    CDQ='.state, (.comments[] | select(.body | startswith("vid: decision ")) | [(.body | split("\n") | .[0]), (.body | split("\n") | .[1] // ""), (.author.login // "-"), .createdAt] | @tsv)'
    if ghc issue view "$N" -R "$REPO" --json state,comments --jq "$CDQ" > "$W/cd" 2> "$W/e"; then   # a line end's CR is @tsv's two characters
      tr -d '\r' < "$W/cd" | awk -F'\t' -v OFS='\t' 'NR == 1 { s = tolower($1); c = a = d = "-"; next } { sub(/(\\r|[ \t])*$/, "", $1); sub(/(\\r|[ \t])*$/, "", $2) } $2 == "ticket: accepted" && $1 ~ /^vid: decision [0-9a-f]+$/ && length($1) >= 21 { c = substr($1, 15); a = $3; d = $4 } END { print s, c, a, d }'
    elif grep -qi 'could not resolve to an issue' "$W/e"; then printf 'not-found\t-\t-\t-\n'
    else sed 's/^/    /' "$W/e" >&2; gref "#$N could not be read"; fi; exit 0 ;;

  spec-fetch)   # GM-3 S1: read only, the spec repository's main fetched into ViD's copy, .vid/spec.git; nothing pushed
    # its main read on its own first, a failed read refused with git's words (an absent main is a read that succeeded)
    tw; if xlocal; then XFETCH=yes; specgit; echo "ViD github: ViD's exports, kept in the project, read into .vid/spec.git, the newest ${SM:-none}"; exit 0; fi   # FB-3 B2: no network, but the one move of pushed exports (specloc)
    [ -z "$SPEC" ] || { U=$(rurl "$SPEC" 2>/dev/null) && [ -n "$U" ] || gref "no access to the spec repository $SPEC: gh repo view $SPEC failed"
      gn git ls-remote "$U" refs/heads/main > /dev/null 2> "$W/sle" || { sed 's/^/    /' "$W/sle" >&2; gref "the spec repository $SPEC could not be read (git ls-remote, the lines above)"; }; }
    specgit; echo "ViD github: the spec repository $SPEC read into .vid/spec.git, its main ${SM:-none}"; exit 0 ;;

  spec-setup)   # v0.26.10.12.3 (R2, main 436–448): the private spec repository, made once, then an export
    tw
    ! xlocal || gref "with layout: one in GitHub manual ViD's export is kept in the project (FB-3 B2): there is no spec repository to make"
    [ -n "$SPEC" ] || gref ".vid/tw/settings names no spec-repo: <owner>/<name>"
    case "$SPEC" in */*/*|/*|*/|*[!A-Za-z0-9._/-]*) gref "spec-repo: '$SPEC' is not <owner>/<name>" ;; */*) ;; *) gref "spec-repo: '$SPEC' is not <owner>/<name>" ;; esac
    [ "$SPEC" != "$REPO" ] || gref "spec-repo: names the code repository $REPO — the spec repository is another, <project>-spec"
    rc=0; mkrepo spec-repo "$SPEC" || rc=$?   # FB-2 A1
    [ "$rc" != 2 ] || gref "$SPEC exists and is not private — ViD's spec repository is private; make it private, or name another"
    [ "$rc" = 0 ] || gref "the spec repository $SPEC could not be made"
    if [ "$MKD" = created ]; then echo "ViD github: the spec repository $SPEC made, private"; else echo "ViD github: the spec repository $SPEC exists (private)"; fi
    [ "${1:-}" != --make-only ] || exit 0   # v0.26.10.26.7 (R12)
    sh "$0" spec-export; exit $? ;;

  spec-export)   # v0.26.10.12.3 (R2, main 450–494 less the spec-export: key and its ! entries): always R2's paths
    tw; exptree say; specgit; XO=$SPEC; ! xlocal || XO="the export kept in the project"
    # FB-3 B2: back in GitHub auto (or with two repositories) the line kept in the project meanwhile (refs/vid/export, XH; in a project
    # that was ever in GitHub manual, wasmanual: any other pushes after the spec repository's main alone) is followed and pushed whole: SM the newest of it and of the spec repository's main (RM); each on its own line, both are the commit's parents (XP)
    RM=$SM; XP=''; XH=$(git rev-parse -q --verify "$XR^{commit}" 2>/dev/null || true)
    wasmanual || XH=''
    if ! xlocal && [ -n "$XH" ] && [ "$XH" != "$SM" ]; then
      if [ -z "$SM" ] || git --git-dir="$SG" merge-base --is-ancestor "$SM" "$XH" 2>/dev/null; then SM=$XH; elif ! git --git-dir="$SG" merge-base --is-ancestor "$XH" "$SM" 2>/dev/null; then XP=$XH; fi; fi
    ! manual || TR=$(mtree "$SM" "$TR") || gref "the export could not be put beside the files of $SPEC's main no export put there"   # GM-2 T1: they are kept
    if [ -n "$SM" ] && [ "$RM" = "$SM" ] && [ -z "$XP" ] && [ "$(git --git-dir="$SG" rev-parse "$SM^{tree}")" = "$TR" ]; then twlog "export $SM from=$H state=unchanged at=$(now)"; xfollow || true
      echo "ViD github: the export at $(printf '%.12s' "$H") changes nothing — $XO stays at $(printf '%.12s' "$SM")"; exit 0; fi
    # SPEC-ON-GITHUB R5: there is a change to make: the spec saved in its home first, or no export
    homesave > "$W/hsv" 2>&1 || { sed 's/^/    /' "$W/hsv" >&2; gref "the spec is not saved on GitHub yet: $(grep -v '^[[:space:]]*$' "$W/hsv" | tail -n 1 | sed 's/^ViD github: //; s/^refused — //')"; }
    [ ! -s "$W/hsv" ] || cat "$W/hsv"
    set -- -m "ViD export of $(printf '%.12s' "$H")" -m "from: $H" -m "paths: $(paste -sd ' ' "$W/xp")"; [ -z "$XP" ] || set -- -p "$XP" "$@"; [ -z "$SM" ] || set -- -p "$SM" "$@"
    # FB-3 B2: kept in the project, its dates are the applied commit's, so the same spec on the same parent is the same commit
    XD=''; ! xlocal || XD=$(git log -1 --format=%cI "$H")
    # authored and committed as ViD <vid@export.invalid> — no one's address (.invalid is reserved), in the call's own
    # environment, so neither git config nor an exported GIT_AUTHOR_*/GIT_COMMITTER_* overrides it (main's v0.26.10.17)
    if [ -n "$SM" ] && [ "$RM" != "$SM" ] && [ "$(git --git-dir="$SG" rev-parse "$SM^{tree}")" = "$TR" ]; then C=$SM; else   # FB-3 B2: the line's newest holds it already
    C=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid GIT_AUTHOR_DATE="$XD" GIT_COMMITTER_DATE="$XD" \
      git --git-dir="$SG" commit-tree "$TR" "$@") || gref 'the export commit could not be made'; fi
    if xlocal; then git --git-dir="$SG" update-ref refs/heads/main "$C" && xfollow || gref "the export could not be kept in the project ($XR, forward only)"
      twlog "export $C from=$H state=local at=$(now)"; echo "ViD github: exported $(paste -sd ' ' "$W/xp") at $(printf '%.12s' "$H") as $(printf '%.12s' "$C"), kept in the project"; exit 0; fi
    # fast-forward only, never forced: no + and no --force, so a remote that moved is a refusal
    gct 'git push'; git --git-dir="$SG" push -q "$SURL" "$C:refs/heads/main" 2> "$W/xpush" || { sed 's/^/    /' "$W/xpush" >&2; gref "the export could not be pushed to $SPEC (a fast-forward of main only)"; }
    git --git-dir="$SG" update-ref refs/heads/main "$C"; xfollow || true
    twlog "export $C from=$H state=pushed at=$(now)"
    echo "ViD github: exported $(paste -sd ' ' "$W/xp") at $(printf '%.12s' "$H") to $SPEC as $(printf '%.12s' "$C")"; exit 0 ;;

  spec-publish)   # GM-4 K13 (J4): spec-publish [#<pr>] [--words "<w>"] [<export commit>], with layout: one, the export commit's spec tree put into spec-path:
    # (docs/specs while missing; FP-P1 F-40: in GitHub manual, once main exists, refused with none and no earlier spec-published line) on the code repository through GitHub's git data API alone: each file of the export a blob, spec-stamp:
    # (optional, a file inside the folder) holding the export commit, and (FB-3 B1) one tree on main's tree with those files at the folder
    # (main's commit and its tree read from .vid/code, the copy ViD fetches; no file of the code read or sent), one commit on main, the
    # branch vid-spec/<12 hex>, a pull request of it and a publish ticket (an issue labelled <prefix>spec) naming it. Refused, nothing
    # posted: with any layout but one; for a folder or stamp that leaves the folder (an entry outside spec-path is never sent); for an
    # export entry no plain file (a submodule, or a name holding a quote, a backslash or a control byte). With no main on the code
    # repository yet, one line, exit 0, nothing posted. A call that failed part way is finished by the next: the branch, left made,
    # moved to the new commit; a pull request open on it reused; the publish logged once the pull request exists, and the publish
    # ticket, logged `spec-ticket pr=<n> issue=<i> at=<time>`, made alone when it is all that is owed. Nothing more when the newest
    # spec-published line names this export, this folder and this stamp (spdone) and its ticket is made: a changed folder or stamp is
    # published again. Nothing pushed from this machine, and ViD merges nothing: the team merges it.
    # FB-3 B1: it changes only files ViD put there. Kept: every file of main's folder the export lacks; overwritten: a path the export
    # holds, and the stamp; deleted: a path the export no longer holds (an older stamp too) whose file on main is the one an earlier
    # spec-published export of this folder, ViD's own, put there, so a first publish deletes nothing. The folder's names and ids
    # (fold) are read before the tree is made, and once after the tree call, so a tree that does not hold the export is refused.
    # SPEC-ON-GITHUB R9: the files it replaces that somebody edited there (edited) are named, ten at most and then how many more: in the
    # pull request's body, after ViD's text, and in one line, `ViD github: replaces files edited in <folder>: <paths>`, once the publish is logged
    # FB-3 B1, spec-publish: hand, in GitHub manual (GitHub auto publishes as ever): the team publishes by its own process and nothing is written to GitHub. The code repository is
    # fetched; the folder read at main, or at pull request #<pr>'s head (closed and not merged, refused). Every file of the export there: logged `spec-published
    # pr=<pr|-> export= path= stamp= at= by=hand[ words=]` (the stamp's form is the team's, not read). Not there: the export laid out in
    # .vid/spec-out/<12>/files with changes.tsv (`new|changed|gone <path>`; not saved, made again each call), and refused (exit 1),
    # naming the folder. A by=hand line makes no publish ticket and is never replaced (spreplace).
    # Logged `spec-published pr=<n> export=<12 hex> path=<folder> stamp=<file|-> at=<time>`, and (FB-1 B6) ` words="<w>"` last when the
    # owner's words were given, quoted as tw-post's are (in GitHub auto blank words are no words); whether they are required is the skill's rule
    # FB-1 B5: a git data call that itself fails, or a close of FB-1 B1's that fails, exits 5, the call unfinished, not refused (1 is a
    # rule's refusal): .vid/tw/spec-owed (saved with the records) holds the export, one line, until a call exits 0. FB-2 B1: one rule
    # for every call: the flag SPX set before tw (its auth inside it), a refusal right after a failed GitHub or git network call is
    # spfail (gref, keeperr), GitHub's reply on the line; a refusal after calls that succeeded stays a rule's (exit 1)
    # FB-1 B5: spfail <why>, the call unfinished: the marker written (the export, or the log's newest export before it is known; none
    # while there is no export), exit 5; FB-2 B2: and logged `spec-failed export=<12|-> at=<time> why="<the line>"` (quotes as ');
    # spok, a call that finishes: the marker gone
    SPX=yes; E12=''; EDL=''
    spfail() { _e=$E12; [ -n "$_e" ] || _e=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' .vid/tw/log 2>/dev/null); [ -z "$_e" ] || { printf '%s\n' "$_e" > "$W/so" && put .vid/tw/spec-owed < "$W/so"; }
      twlog "spec-failed export=${_e:--} at=$(now) why=\"$(printf '%s' "$*" | tr '\t\n\r' '   ' | tr '"' "'")\""; echo "ViD github: not finished — $*" >&2; exit 5; }
    spok() { rm -f .vid/tw/spec-owed; }
    tw; SPUB=yes; WO=''; WS=''; PN=''; EA=''; while [ $# -gt 0 ]; do case $1 in --words) [ $# -ge 2 ] || usage; WO=$2; WS=1; shift 2 ;; '#'*) PN=${1#?}; case $PN in ''|*[!0-9]*) usage ;; esac; shift ;; *) [ -z "$EA" ] || usage; EA=$1; shift ;; esac; done
    HND=''; ! manual || [ "$(twkey spec-publish)" != hand ] || HND=yes; [ -z "$PN" ] || [ -n "$HND" ] || gref "#$PN is read as the team's own publish in GitHub manual with the setup's spec-publish: hand alone (sh checks/planner.sh setup spec-publish hand --words \"<their words>\") — nothing posted"   # FB-3 B1
    [ -z "$WS" ] || [ -n "$(printf '%s' "$WO" | tr -d '[:space:]')" ] || manual || WS=''; WQ=$(printf '%s' "$WO" | tr '\t\n\r' '   ' | tr '"' "'")
    [ "$(twkey layout)" = one ] || gref "layout: $(twkey layout | grep . || echo separate): the spec reaches the team by the spec repository's export alone (sh checks/github.sh spec-export); spec-publish is layout: one's — nothing posted"
    spdest
    spplain || gref "spec-path: '$SP' is no folder inside the code repository (a plain path from its top): nothing outside the folder is ever published — nothing posted"
    case "$SS" in '') ;; /*|.|..|./*|../*|*/../*|*/..|*/.|*/./*|*//*|*/|*[!A-Za-z0-9._/-]*) gref "spec-stamp: '$(twkey spec-stamp)' is no file inside spec-path: $SP: an entry outside the folder is never published — nothing posted" ;; esac
    specgit; E=${EA:-$(awk '$1 == "export" { v = $2 } END { print v }' .vid/tw/log 2>/dev/null)}; [ -n "$E" ] || gref 'no export yet: sh checks/github.sh spec-export first — nothing posted'
    E=$(git --git-dir="$SG" rev-parse -q --verify "$E^{commit}") || gref "the export $EA is not in ViD's copy of the spec repository (.vid/spec.git) — nothing posted"; E12=$(printf %.12s "$E")
    # spticket <pr>: the publish ticket naming the pull request, logged `spec-ticket pr=<n> issue=<i> at=<time>` once made. FP-P1 F-42:
    # sptext <pr>, its body ($W/pt) and title (TI), the common conventional form, which a republish's edit sets again
    sptext() { printf 'vid: pull request #%s brings the spec at export %s into the folder %s. Merge it before working on a ticket that quotes this export, then close this issue.\n' "$1" "$E12" "$SP" > "$W/pt"
      TI="docs(spec): merge the spec at export $E12 into $SP"; ! pron || { prfill spec-ticket "$TI" "$W/pt"; TI=$PFT; cp "$W/pf/body" "$W/pt"; }; }   # BL2-3 §5: the team's form
    spticket() { sptext "$1"
      ghc label create "${PFX}spec" -R "$REPO" --force --description 'ViD: the spec published' > /dev/null || gref "pull request #$1 is made, but the label ${PFX}spec could not be: sh checks/github.sh spec-publish again makes its publish ticket"
      I=$(PKIND=spec-ticket ghc issue create -R "$REPO" --title "$TI" --body-file "$W/pt" --label "${PFX}spec" | num_of_url) && [ -n "$I" ] || gref "pull request #$1 is made, but its publish ticket could not be: sh checks/github.sh spec-publish again makes it"
      twlog "spec-ticket pr=$1 issue=$I at=$(now)"; prparent spec-ticket "$I"; }
    # FP-P1 F-42: the titles in the common conventional form; the pull request's body ($W/pb), its first sentence in the commit message.
    # BL2-3 §5: spdraft, TPF and $W/pbf the pull request's title and body in the team's form pr when one is recorded, else today's
    # SP-F70: spdecs, $W/pdx the decisions this publish brings the folder, for the form's {vid-decisions}: each line of the export's
    # DECISIONS.md with a why: that the newest publish of another export into this folder did not hold, `- <choice> | why: <why>`, a hundred lines
    # and 30,000 characters at most (GitHub takes 65,536 in a description), then one line counting the rest; empty when there are none
    spdecs() { : > "$W/pdo"; grep '^spec-published ' .vid/tw/log 2>/dev/null | SPF=$SP awk '{ p = index($0, " words=\""); if (p) $0 = substr($0, 1, p - 1); e = ""; f = ""; for (i = 2; i <= NF; i++) { if ($i ~ /^export=/) e = substr($i, 8); if ($i ~ /^path=/) f = substr($i, 6) } if (f == ENVIRON["SPF"]) print e }' | grep -vxF "$E12" | tail -n 1 > "$W/pdp0" || :
      _po=$(cat "$W/pdp0"); [ -z "$_po" ] || git --git-dir="$SG" show "$_po:DECISIONS.md" > "$W/pdo" 2> /dev/null || :; git --git-dir="$SG" show "$E:DECISIONS.md" > "$W/pdn" 2> /dev/null || :
      awk -v OLD="$W/pdo" 'BEGIN { while ((getline l < OLD) > 0) { sub(/\r$/, "", l); O[l] = 1 } } { sub(/\r$/, "") } !/^- / || ($0 in O) || !(p = index($0, " | why:")) { next }
        { c = substr($0, 3, p - 3); w = substr($0, p + 7); if (q = index(w, " | ")) w = substr(w, 1, q - 1); gsub(/\*\*/, "", c); sub(/^[ \t]+/, "", w); l = "- " c " | why: " w; b += length(l); if (++n <= 100 && b <= 30000) print l; else m++ }
        END { if (m) print "- " m " more | why: each is in this export\047s DECISIONS.md" }' "$W/pdn" > "$W/pdx"; }
    spdraft() { TP="docs(spec): the spec at export $E12, into $SP"; BR=vid-spec/$E12
      { printf 'vid: this pull request brings the spec ViD exported, export %s, into the folder %s, and changes nothing outside it.' "$E12" "$SP"; [ -z "$SS" ] || printf ' The file %s/%s names the export.' "$SP" "$SS"
        printf '\n\nMerge it before working on a ticket that quotes this export. ViD merges nothing.\n'
        [ -z "$EDL" ] || printf "\nThese files were changed in this folder since ViD last wrote them. Merging replaces the changes; they stay in this repository's history. To bring one into the spec, tell the person in charge of it: %s\n" "$EDL"; } > "$W/pb"
      TPF=$TP; cp "$W/pb" "$W/pbf"; ! pron || { spdecs; prfill pr "$TP" "$W/pb" "$W/pdx"; TPF=$PFT; cp "$W/pf/body" "$W/pbf"; }; }
    # spbody <ticket>: PBT, the pull request's body: with the team's rules $W/pbt, $W/pbf with the first-line rule's line and each pr
    # trailer rule's once its ticket is known (BL2-3 §5, SP-F70); else today's $W/pb
    spbody() { PBT=$W/pb; pron || return 0; PBT=$W/pbt; cp "$W/pbf" "$W/pbt"; [ -n "${1:-}" ] || return 0; prfirst "$1" "$W/pbf" > "$W/pbt"; prtrail pr "$1" > "$W/ptr"; [ ! -s "$W/ptr" ] || { printf '\n'; cat "$W/ptr"; } >> "$W/pbt"; }
    # GM-4 proof D6: each git data call's reply kept ($W/gde), so a refusal says what GitHub answered (gw)
    gd() { SPUB=yes ghc api -X POST "repos/$REPO/git/$1" --input "$W/pj" --jq "$2" 2> "$W/gde"; }
    # spmsg [<ticket>]: the commit's JSON ($W/pj), on MC with the tree TOP: the title, the body's first sentence, and the trailer.
    # BL2-3 §5: with the team's rules and a form commit or a commit trailer rule, the form filled (sprmsg) and each trailer rule's line, or
    # with none of them `Issue: #<ticket>`, the message escaped for JSON
    spmsg() { if pron && { tr -d '\r' < .vid/tw/post-rules | grep -q '^form	commit	' || [ -n "$(prrules commit trailer)" ]; }; then sprmsg "${1:-}"; return; fi
      printf '{"message":"%s\\n\\n%s%s","tree":"%s","parents":["%s"],"author":{"name":"ViD","email":"vid@export.invalid"}}\n' "$TP" "$(sed -n '1{s/\. .*/./;p;}' "$W/pb")" "${1:+\\n\\nIssue: #$1}" "$TOP" "$MC" > "$W/pj"; }
    sprmsg() { sed -n '1{s/\. .*/./;p;}' "$W/pb" > "$W/cmb"; prfill commit "$TP" "$W/cmb"
      { printf '%s\n\n' "$PFT"; awk 'NF { p = 1 } p { L[++n] = $0; if (NF) m = n } END { for (i = 1; i <= m; i++) print L[i] }' "$W/pf/body"
        if [ -n "${1:-}" ]; then prtrail commit "$1" > "$W/ctr"; [ -s "$W/ctr" ] || printf 'Issue: #%s\n' "$1" > "$W/ctr"; printf '\n'; cat "$W/ctr"; fi; } > "$W/cm"
      printf '{"message":"%s","tree":"%s","parents":["%s"],"author":{"name":"ViD","email":"vid@export.invalid"}}\n' "$(sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e "s/$(printf '\t')/\\\\t/g" -e "s/$(printf '\r')/\\\\r/g" "$W/cm" | awk 'BEGIN { ORS = "" } { print (NR > 1 ? "\\n" : "") $0 }')" "$TOP" "$MC" > "$W/pj"; }
    # sptrl <ticket>: the one line a trailer step that failed leaves (today's; BL2-3 §5: with trailer rules, the team's trailers named)
    sptrl() { if pron && prnum; then echo "ViD github: the team's trailers$([ -z "$(prrules pr first-line)" ] || echo ' and first line') naming ticket #$1 are not all on pull request #$P and its commit: a check that wants them fails until the next publish"
      else echo "ViD github: the pull request's commit does not name its ticket #$1: a check that wants it fails until the next publish"; fi; }
    # BL2-3 §5: spcheck <pr> [owed], the three drafts (spdraft's, the ticket's naming that pull request, and the commit's) checked against
    # the team's title and section rules by the main path before its first git data call: a breach posts nothing. The owed ticket's
    # call (owed) checks what it posts: the ticket's draft, and the commit's when spowed makes the trailer commit; the pull request,
    # posted already, is not posted again, so its breach refuses nothing and is kept in $W/pdp for one line after the ticket. Each
    # trailer rule is checked against its team's line too (post-rules.sh trailer, the number not known yet): a difference refuses both;
    # then the filled pull request body and commit message are parsed by git, and a trailer line git does not list refuses both
    spcheck() { pron || return 0; : > "$W/pdc"; : > "$W/pdp"; _pq=$W/pdc; [ -z "${2:-}" ] || _pq=$W/pdp
      for _tp in 'trailer pr' 'trailer commit' 'first-line pr'; do sh "$HERE/post-rules.sh" "${_tp% *}" "${_tp#* }" '{issue}' > "$W/ptc" 2>&1 || cat "$W/ptc" >> "$W/pdc"; done
      printf '%s\n' "$TPF" > "$W/pdt"; sh "$HERE/post-rules.sh" check pr "$W/pdt" "$W/pbf" >> "$_pq" 2>&1 || :
      sptext "$1"; printf '%s\n' "$TI" > "$W/pdt"; sh "$HERE/post-rules.sh" check spec-ticket "$W/pdt" "$W/pt" >> "$W/pdc" 2>&1 || :
      if [ -z "${2:-}" ] || prnum; then
        sed -n '1{s/\. .*/./;p;}' "$W/pb" > "$W/cmb"; prfill commit "$TP" "$W/cmb"; sh "$HERE/post-rules.sh" check commit "$W/pf/title" "$W/pf/body" >> "$W/pdc" 2>&1 || :; fi
      [ ! -s "$W/pdc" ] || gref "$(paste -sd '|' "$W/pdc" | sed 's/|/; /g') — nothing posted"
      # the filled pull request body and commit message, their ticket's number a stand-in, parsed by git: each trailer line listed
      # (the owed ticket's call adds them to the body GitHub holds: that body read, as spowed will read it)
      if [ -n "$(prrules pr trailer)" ]; then if [ -n "${2:-}" ]; then ghc pr view "$1" -R "$REPO" --json body --jq .body > "$W/tpb" 2> "$W/gde" || gref "the body of pull request #$1 could not be read$(gw) — nothing posted"; else cp "$W/pbf" "$W/tpb"; fi; prtrail pr '{issue}' > "$W/ptr"; [ ! -s "$W/ptr" ] || { printf '\n'; cat "$W/ptr"; } >> "$W/tpb"; trparse "$W/tpb" "pull request's body"; fi
      if [ -n "$(prrules commit trailer)" ]; then TOP=${TOP:-}; MC=${MC:-}; sprmsg '{issue}'; trparse "$W/cm" "commit's message"; fi   # its tree and parent unread yet
      [ ! -s "$W/pdc" ] || gref "$(paste -sd '|' "$W/pdc" | sed 's/|/; /g') — nothing posted"; }
    # BL2-3 §5: spowed <pr>, the call that makes a publish ticket an earlier call left owed adds the trailers: the pull request's body as
    # GitHub holds it with each pr trailer rule's line, then one commit on the branch head's tree and parent (.vid/code, fetched) with
    # the commit's trailers, the branch moved to it; a step that fails leaves the publish as made, one line (TRL), never retried
    spowed() { TRL=''; spdraft
      { ghc pr view "$1" -R "$REPO" --json body --jq .body > "$W/pob" 2> "$W/gde" && prtrail pr "$I" > "$W/ptr" && prfirst "$I" "$W/pob" > "$W/pbt" && { { [ ! -s "$W/ptr" ] && [ ! -s "$W/prl" ]; } || { { [ ! -s "$W/ptr" ] || { printf '\n'; cat "$W/ptr"; } >> "$W/pbt"; } && SPUB=yes ghc pr edit "$1" -R "$REPO" --body-file "$W/pbt" > /dev/null 2> "$W/gde"; }; } &&
        sh "$0" results-fetch > /dev/null 2>&1 && _hc=$(git --git-dir=.vid/code cat-file commit "refs/heads/$BR" 2>/dev/null) && TOP=$(printf '%s\n' "$_hc" | sed -n 's/^tree //p' | head -n 1) && MC=$(printf '%s\n' "$_hc" | sed -n 's/^parent //p' | head -n 1) &&
        [ -n "$TOP" ] && [ -n "$MC" ] && spmsg "$I" && PC=$(gd commits .sha) && [ -n "$PC" ] && printf '{"sha":"%s","force":true}\n' "$PC" > "$W/pj" && SPUB=yes ghc api -X PATCH "repos/$REPO/git/refs/heads/$BR" --input "$W/pj" --jq .ref > /dev/null 2> "$W/gde"; } || { rm -f "$W/gfail"; TRL=$(sptrl "$I"); }; }
    # FB-1 B1: spreplace <pr>: each pull request of an earlier spec-published line but <pr> (a republish of the same export to a
    # changed folder or stamp reuses its own), with no `spec-replaced pr=<it>` line yet, in two halves, each on its own: the pull
    # request, open, told `vid: replaced by pull request #<pr> …` and closed (merged or closed already: left as it is); its publish
    # ticket (spec-ticket), open, told `vid: replaced by #<ticket> …` and closed, unless its pull request was merged. Each item's
    # comments are read first (FB-3 B1: a by=hand line, the team's own publish, is none of them), so one opening `vid: replaced by` there is never posted again and only the close is tried. Logged
    # `spec-replaced pr=<old> by=<pr> issue=<i|-> at=<time>` once both halves are done; a half not done leaves the call unfinished
    # (exit 5), and the next call tries it again. FB-2 B2: each failed call's reply kept as it happens (rpk, $W/rpw: `#<old>: <reply>`,
    # never $W/gfail, which a later call that succeeds removes) and put on spfail's line, so on its spec-failed line
    RPL='.state + "\t" + ([.comments[].body | select(startswith("vid: replaced by"))] | length | tostring)'
    rpk() { _ro=$1; shift; _rk=0; "$@" 2> "$W/rpe" || _rk=$?; cat "$W/rpe" >&2; [ "$_rk" = 0 ] && return 0; _g=$(ghwhy "$W/rpe"); [ -z "$_g" ] || printf '#%s: %s\n' "$_ro" "$_g" >> "$W/rpw"; return "$_rk"; }
    spreplace() { _rf=''; : > "$W/rpw"
      for _o in $(grep -vE "$BYH" .vid/tw/log | sed -n 's/^spec-published pr=\([0-9][0-9]*\) .*/\1/p' | sort -un); do [ "$_o" != "$1" ] || continue; ! grep -q "^spec-replaced pr=$_o " .vid/tw/log || continue
        _oi=$(sed -n "s/^spec-ticket pr=$_o issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1); _pk=1; _tk=1
        _ps=$(rpk "$_o" ghc pr view "$_o" -R "$REPO" --json state,comments --jq "$RPL" 2>/dev/null) || _ps=''; _pst=$(printf '%s' "$_ps" | cut -f1)
        case $_pst in OPEN) if [ "$(printf '%s' "$_ps" | cut -f2)" = 0 ]; then printf 'vid: replaced by pull request #%s, the spec at export %s; nothing of this one is to merge.\n' "$1" "$E12" > "$W/rp" && rpk "$_o" ghc pr comment "$_o" -R "$REPO" --body-file "$W/rp" > /dev/null || _pk=''; fi
            [ -z "$_pk" ] || rpk "$_o" ghc pr close "$_o" -R "$REPO" > /dev/null || _pk='' ;;
          MERGED|CLOSED) ;; *) _pk='' ;; esac
        if [ -n "$_oi" ]; then case $_pst in '') _tk='' ;; MERGED) ;; *)   # its pull request's state unread: the ticket waits for the next call
          _is=$(rpk "$_oi" ghc issue view "$_oi" -R "$REPO" --json state,comments --jq "$RPL" 2>/dev/null) || _is=''
          case $(printf '%s' "$_is" | cut -f1) in OPEN) if [ "$(printf '%s' "$_is" | cut -f2)" = 0 ]; then printf 'vid: replaced by #%s: merge pull request #%s instead.\n' "$I" "$1" > "$W/ri" && rpk "$_oi" ghc issue comment "$_oi" -R "$REPO" --body-file "$W/ri" > /dev/null || _tk=''; fi
              [ -z "$_tk" ] || rpk "$_oi" ghc issue close "$_oi" -R "$REPO" > /dev/null || _tk='' ;;
            CLOSED) ;; *) _tk='' ;; esac ;; esac; fi
        if [ -n "$_pk" ] && [ -n "$_tk" ]; then twlog "spec-replaced pr=$_o by=$1 issue=${_oi:--} at=$(now)"; else _rf="$_rf${_rf:+,} #$_o"; fi
      done
      _g=$(paste -sd '|' "$W/rpw" | sed 's/|/; /g'); [ -z "$_rf" ] || spfail "pull request #$1 is made; the older$_rf or its ticket could not be closed${_g:+ (GitHub: $_g)}: spec-publish again closes it"; }
    # GM-4 K13: published already: nothing more, but the publish ticket when a call failed after the pull request was made; FB-1 B1:
    # and the older folder pull requests' close, when a call stopped before it was done
    LP=$(grep '^spec-published ' .vid/tw/log 2>/dev/null | tail -n 1 || true); if spdone "$E12" && [ -z "$PN" ]; then P=$(kv "$LP" pr)
      if [ -n "$HND" ] || printf '%s\n' "$LP" | grep -qE "$BYH"; then echo "ViD github: the export $E12 is published into $SP already ($([ "$P" = - ] && echo 'on main' || echo "pull request #$P"))"; spok; exit 0; fi   # FB-3 B1
      I=$(sed -n "s/^spec-ticket pr=$P issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1)
      if [ -n "$I" ]; then echo "ViD github: the export $E12 is published into $SP already (pull request #$P)"; spreplace "$P"; spok; exit 0; fi
      spdraft; spcheck "$P" owed; spticket "$P"; TRL=''; ! pron || ! prnum || spowed "$P"
      echo "ViD github: the export $E12 is published into $SP (pull request #$P): its publish ticket #$I made"; [ -z "$TRL" ] || echo "$TRL"
      [ ! -s "$W/pdp" ] || echo "ViD github: pull request #$P was posted before these rules: the team's check may fail on it until the next export's publish; mend it by hand if the team needs it now"
      spreplace "$P"; spok; exit 0; fi
    # the entries, each read whole (a newline in a name as \001); every one a plain file or link, and at its place inside the folder
    git --git-dir="$SG" ls-tree -r -z "$E" > "$W/pe0" || gref "the export $E12 could not be read — nothing posted"; tr '\n\000' '\001\n' < "$W/pe0" > "$W/pe"
    awk -F'\t' -v P="$SP" '{ split($1, m, " "); p = $2; f = P "/" p
        if (m[2] != "blob" || p ~ /["\\]/ || p ~ /[[:cntrl:]]/ || index(f, P "/") != 1 || f ~ /(^|\/)\.\.?(\/|$)/) print p }' "$W/pe" | tr '\001' ' ' > "$W/pbad"
    [ ! -s "$W/pbad" ] || gref "the export $E12 holds $(head -n 1 "$W/pbad"), which the folder $SP cannot take as a plain file of its own — nothing posted"
    [ -z "$SS" ] || ! awk -F'\t' -v s="$SS" '$2 == s || index(s, $2 "/") == 1 || index($2, s "/") == 1 { f = 1 } END { exit !f }' "$W/pe" || gref "spec-stamp: $SS is a file of the export itself — nothing posted"
    STB=''; if [ -n "$SS" ] && [ -z "$HND" ]; then STB=$(printf '%s\n' "$E" | git --git-dir="$SG" hash-object -w --stdin) || gref 'the stamp could not be made — nothing posted'; fi
    # main: its commit and tree, from .vid/code, fetched first (FB-3 B1)
    # GM-4 K13: a code repository with no main yet (the normal start, before the skeleton merges) has no folder to publish into: one
    # line, exit 0, nothing posted; the export goes there by a later call once main exists
    # FB-2 B1: main's fetch (results-fetch, its own process) keeps its reply ($W/rfe); main on GitHub and not in .vid/code is the call
    # unfinished (exit 5, the fetch's reply, or a later read's), never a rule
    # FB-3 B1: the fetch is made first, each call, so the folder is read, and what is deleted decided, as main stands
    RF=''; sh "$0" results-fetch > /dev/null 2> "$W/rfe" || RF=no
    MC=$(git --git-dir=.vid/code rev-parse -q --verify refs/heads/main 2>/dev/null) || {
      CU=$(rurl "$REPO" 2>/dev/null) && [ -n "$CU" ] && keeperr gn git ls-remote "$CU" refs/heads/main > "$W/pm" 2>/dev/null && [ ! -s "$W/pm" ] &&
        { echo "ViD github: the code repository has no main yet, so no folder $SP to publish the export $E12 into: nothing posted; it goes there once main exists"; spok; exit 0; }
      [ -f "$W/gfail" ] || cp "$W/rfe" "$W/gfail" 2>/dev/null || : > "$W/gfail"; gref "the code repository's main is not in .vid/code (sh checks/github.sh results-fetch) — nothing posted; the next call fetches it"; }
    [ -z "$RF" ] || { cp "$W/rfe" "$W/gfail"; gref 'the code repository could not be fetched into .vid/code — nothing posted; the next call fetches it'; }
    # FP-P1 F-40: in GitHub manual, once main exists, the first publish asks for the folder: no spec-path: line and no earlier
    # spec-published line is refused, nothing posted (a project that published already goes on into docs/specs; GitHub auto as ever)
    ! manual || [ -n "$(twkey spec-path)" ] || grep -q '^spec-published ' .vid/tw/log 2>/dev/null || gref "the setup names no folder of the code repository for the spec. Ask the owner where the team keeps ViD's spec (the folder of an earlier ViD stamp file, if the team has one; docs/specs if none): sh checks/planner.sh setup spec-path <folder> --words \"<their words>\", and spec-stamp <file> if the team keeps one — nothing posted"
    MT=$(git --git-dir=.vid/code cat-file commit "$MC" 2>/dev/null | sed -n '1s/^tree //p'); [ -n "$MT" ] || gref "main's tree could not be read from .vid/code — nothing posted"
    # expf <export commit> <stamp|->: `<blob id>\t<path>` of each file a publish of that export put in the folder, its stamp too
    expf() { git --git-dir="$SG" ls-tree -r -z "$1" | tr '\n\000' '\001\n' | sed 's/^[0-9]* [a-z]* //'; [ "$2" = - ] || printf '%s\t%s\n' "$(printf '%s\n' "$1" | git --git-dir="$SG" hash-object --stdin)" "$2"; }
    # olds [all]: $W/olds, `<blob id>\t<path>` of each file an earlier publish of this folder put there (ViD's own, its stamp too; all: the
    # team's too) that this export and its stamp do not hold; was: those of them in $W/fold unchanged, by path
    olds() { : > "$W/ol0"; grep '^spec-published ' .vid/tw/log 2>/dev/null | if [ "${1:-}" = all ]; then cat; else grep -vE "$BYH"; fi > "$W/ol1"
      while IFS= read -r _l; do [ "$(kv "$_l" path)" = "$SP" ] && _x=$(git --git-dir="$SG" rev-parse -q --verify "$(kv "$_l" export)^{commit}" 2>/dev/null) || continue
        expf "$_x" "$(kv "$_l" stamp)" >> "$W/ol0"; done < "$W/ol1"
      awk -F'\t' -v S="$SS" 'FILENAME == ARGV[1] { H[$2] = 1; next } $2 != S && !($2 in H) && !U[$0]++' "$W/pe" "$W/ol0" > "$W/olds"; }
    was() { awk 'FILENAME == ARGV[1] { O[$0] = 1; next } $0 in O { sub(/^[^\t]*\t/, ""); print }' "$W/olds" "$W/fold" | sort -u; }
    # SPEC-ON-GITHUB R9: edited, $W/ed, the files of main's folder ($W/fold) this publish replaces or deletes that are neither the new
    # export's nor the last export's merged into this folder, by path; EDL, the line's words for them. That export is the newest
    # spec-published line of this folder whose pull request GitHub shows merged, whoever opened it (a pull request published twice
    # counts by its newest line), or one of main itself (by=hand pr=-); none merged: any file that is not the new export's. A
    # by=hand publish's stamp is the team's own form, not read, so the stamp file it names is never named here. No file differs: no call
    edited() { { cat "$W/px"; [ -z "$STB" ] || printf '%s\t%s\n' "$STB" "$SS"; awk '{ print "-\t" $0 }' "$W/pdel"; } > "$W/ed1"; : > "$W/last"; _skp=''
      awk -F'\t' 'FILENAME == ARGV[1] { N[$2] = $1; next } ($2 in N) && N[$2] != $1' "$W/ed1" "$W/fold" > "$W/ed0"; : > "$W/ed"; [ -s "$W/ed0" ] || return 0
      for _l in $(awk -v P="path=$SP" '/^spec-published / { p = index($0, " words=\""); if (p) $0 = substr($0, 1, p - 1); n++; for (i = 2; i <= NF; i++) { if ($i ~ /^pr=/) R[n] = substr($i, 4); else if ($i ~ /^export=/) X[n] = substr($i, 8); else if ($i ~ /^stamp=/) S[n] = substr($i, 7); else if ($i == P) F[n] = 1; else if ($i == "by=hand") H[n] = 1 } }
          END { for (i = n; i > 0; i--) { if (R[i] != "-" && U[R[i]]++) continue; if (F[i]) print R[i] ":" X[i] ":" (H[i] ? "=" : "") S[i] } }' .vid/tw/log 2>/dev/null); do _n=${_l%%:*}; _st=${_l##*:}; _x=${_l#*:}; _x=${_x%%:*}
        [ "$_n" = - ] || { _ms=$(ghc pr view "$_n" -R "$REPO" --json state --jq .state 2> "$W/gde") || spfail "the state of pull request #$_n could not be read$(gw) — nothing posted; the next call reads it"; [ "$_ms" = MERGED ] || continue; }
        case $_st in =*) _skp=${_st#=}; _st=- ;; esac; ! _x=$(git --git-dir="$SG" rev-parse -q --verify "$_x^{commit}" 2>/dev/null) || expf "$_x" "$_st" > "$W/last"; break; done
      awk -F'\t' -v K="$_skp" 'FILENAME == ARGV[1] { L[$2] = $1; next } $2 != K && L[$2] != $1 { print $2 }' "$W/last" "$W/ed0" | LC_ALL=C sort > "$W/ed"
      EDL=$(awk 'NR <= 10 { o = o (NR > 1 ? ", " : "") $0 } END { if (NR > 10) o = o " and " (NR - 10) " more"; print o }' "$W/ed"); }
    awk -F'\t' '{ split($1, m, " "); print m[3] "\t" $2 }' "$W/pe" > "$W/px"
    if [ -n "$HND" ]; then   # FB-3 B1: the team's own publish, read
      HT=$MT; HW="the code repository's main"; if [ -n "$PN" ]; then HW="pull request #$PN"; HT=$(git --git-dir=.vid/code cat-file commit "refs/pull/$PN/head" 2>/dev/null | sed -n '1s/^tree //p'); [ -n "$HT" ] || gref "pull request #$PN is not on the code repository — nothing posted"
        # closed and not merged, it publishes nothing: its state by spreplace's read
        HS=$(ghc pr view "$PN" -R "$REPO" --json state,comments --jq "$RPL" 2> "$W/gde") || spfail "the state of pull request #$PN could not be read$(gw) — nothing posted; the next call reads it"
        [ "$(printf '%s' "$HS" | cut -f1)" != CLOSED ] || gref "pull request #$PN is closed and not merged, so it publishes nothing: name the one that does — nothing posted"; fi
      fold "$HT"; awk -F'\t' 'FILENAME == ARGV[1] { F[$2] = $1; next } !($2 in F) { print "new\t" $2; next } F[$2] != $1 { print "changed\t" $2 }' "$W/fold" "$W/px" > "$W/hc"
      if [ ! -s "$W/hc" ]; then if spdone "$E12" && [ "$(kv "$LP" pr)" = "${PN:--}" ]; then echo "ViD github: the export $E12 is published into $SP already ($HW)"; else twlog "spec-published pr=${PN:--} export=$E12 path=$SP stamp=${SS:--} at=$(now) by=hand${WS:+ words=\"$WQ\"}"
        echo "ViD github: the export $E12 is in the folder $SP, in $HW: the team's publish recorded, nothing posted"; fi; spok; exit 0; fi
      HN=$(grep -c . "$W/hc" | tr -d ' '); HF=$(head -n 3 "$W/hc" | cut -f2 | paste -sd , - | sed 's/,/, /g'); olds all; was | sed 's/^/gone	/' >> "$W/hc"
      HO=.vid/spec-out/$E12; rm -rf .vid/spec-out; mkdir -p "$HO/files" && git --git-dir="$SG" -c core.autocrlf=false archive "$E" | tar -x -C "$HO/files" && put "$HO/changes.tsv" < "$W/hc" || gref "the export $E12 could not be laid out in $HO — nothing posted"
      gref "the export $E12 is not in the folder $SP of $HW: $HN of its files are not there or differ ($HF$([ "$HN" -le 3 ] || echo ', …')). Laid out in $HO/files, with $HO/changes.tsv; the team publishes it by its own process, then /vid:vid-spec-publish #<its pull request> reads it — nothing posted"; fi
    # FB-3 B1: what this publish deletes: a file ViD put there, dropped from the export and unchanged on main
    olds; fold "$MT"; was > "$W/pdel"; edited
    # BL2-3 §5: the three drafts, the pull request's, the ticket's (its pull request's number unknown yet, 0 in its place) and the commit's,
    # checked against the team's title and section rules before the first git data call: a breach posts nothing
    spdraft; spcheck "${PN:-0}"
    # each file a blob: what GitHub names it must be the export's own
    { awk -F'\t' '{ split($1, m, " "); print m[3] }' "$W/pe"; [ -z "$STB" ] || echo "$STB"; } | sort -u > "$W/pbl"
    for b in $(cat "$W/pbl"); do { printf '{"content":"'; git --git-dir="$SG" cat-file blob "$b" | base64 | tr -d '\n\r'; printf '","encoding":"base64"}\n'; } > "$W/pj" || gref "a file of the export could not be read — nothing posted"
      r=$(gd blobs .sha) || spfail "a file of the export could not be sent (blob $b)$(gw): no branch names what was sent — nothing posted; the next call sends it"
      [ "$r" = "$b" ] || gref "a file of the export could not be sent as itself (blob $b)$(gw "$r" "$b"): no branch names what was sent — nothing posted"; done
    # FB-3 B1: one tree: main's, with the export's files and the stamp at the folder, and each deleted path out; read back by its names and ids
    { printf '{"base_tree":"%s","tree":[\n' "$MT"; awk -F'\t' -v P="$SP/" -v S="$SS" -v SB="$STB" 'FILENAME == ARGV[2] { L[++n] = "{\"path\":\"" P $0 "\",\"mode\":\"100644\",\"type\":\"blob\",\"sha\":null}"; next } { split($1, m, " "); L[++n] = sprintf("{\"path\":\"%s\",\"mode\":\"%s\",\"type\":\"blob\",\"sha\":\"%s\"}", P $2, m[1], m[3]) }
        END { if (S != "") L[++n] = sprintf("{\"path\":\"%s\",\"mode\":\"100644\",\"type\":\"blob\",\"sha\":\"%s\"}", P S, SB); for (i = 1; i <= n; i++) print L[i] (i < n ? "," : "") }' "$W/pe" "$W/pdel"; printf ']}\n'; } > "$W/pj"
    TOP=$(gd trees .sha) || spfail "the folder's tree could not be made$(gw) — nothing posted; the next call makes it"; [ -n "$TOP" ] || gref "the folder's tree could not be made$(gw) — nothing posted"
    fold "$TOP"; [ -z "$STB" ] || printf '%s\t%s\n' "$STB" "$SS" >> "$W/px"
    BADF=$(awk -F'\t' 'FILENAME == ARGV[1] { F[$2] = $1; next } F[$2] != $1 { print $2 " is " (($2 in F) && F[$2] != "" ? F[$2] : "not there") ", the export'"'"'s is " $1; exit }' "$W/fold" "$W/px")
    [ -z "$BADF" ] || gref "the folder's tree could not be made as the export holds it (GitHub made $TOP, where $BADF) — nothing posted"
    # GM-4 K13: a pull request open on the branch (an earlier call's) is reused, never made twice. FP-P1 F-42: it and its spec-ticket line
    # are read before the commit, read only, so a republish's or a retry's one commit names its ticket (`Issue: #<i>`, last)
    ghc pr list -R "$REPO" --state open --head "$BR" --json number,headRefName,state,isDraft,headRefOid,mergeCommit --jq '.[] | [.number, .headRefName, .state, .isDraft, .headRefOid, (.mergeCommit.oid // "-")] | @tsv' > "$W/ppr" || gref "the open pull requests of $BR could not be read — nothing posted: sh checks/github.sh spec-publish again"
    P=$(awk -F'\t' -v b="$BR" '$2 == b && $3 == "OPEN" { print $1; exit }' "$W/ppr"); I=''; [ -z "$P" ] || I=$(sed -n "s/^spec-ticket pr=$P issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1)
    spmsg "$I"; PC=$(gd commits .sha) || spfail "the commit could not be made$(gw) — nothing posted; the next call makes it"; [ -n "$PC" ] || gref "the commit could not be made$(gw) — nothing posted"
    # GM-4 K13: the branch, ViD's own: made, or, left by a call that failed after making it, moved to this commit (forced)
    CU=$(rurl "$REPO") && [ -n "$CU" ] && keeperr gn git ls-remote "$CU" "refs/heads/$BR" > "$W/pbr" 2>/dev/null || gref "the code repository's branches could not be read — nothing posted"
    if [ -s "$W/pbr" ]; then printf '{"sha":"%s","force":true}\n' "$PC" > "$W/pj"; SPUB=yes ghc api -X PATCH "repos/$REPO/git/refs/heads/$BR" --input "$W/pj" --jq .ref > /dev/null 2> "$W/gde" || spfail "the branch $BR, left by an earlier call, could not be moved to the new commit$(gw) — nothing posted; the next call moves it"
    else printf '{"ref":"refs/heads/%s","sha":"%s"}\n' "$BR" "$PC" > "$W/pj"; gd refs .ref > /dev/null || spfail "the branch $BR could not be made$(gw) — nothing posted; the next call makes it"; fi
    # FP-P1 F-42: a reused pull request, and its ticket, given this publish's title and body (a republish into a changed folder); a failed
    # edit is the call unfinished, before anything is logged, and the next call makes both edits again. The publish is logged once the
    # pull request exists, so a call that fails on its ticket leaves that alone owed, made by the next call
    spbody "$I"; if [ -n "$P" ]; then SPUB=yes ghc pr edit "$P" -R "$REPO" --title "$TPF" --body-file "$PBT" > /dev/null 2> "$W/gde" || spfail "pull request #$P could not be given this publish's title and body$(gw): the next call edits it again"
      if [ -n "$I" ]; then sptext "$P"; ghc issue edit "$I" -R "$REPO" --title "$TI" --body-file "$W/pt" > /dev/null 2> "$W/gde" || spfail "the publish ticket #$I could not be given this publish's title and body$(gw): the next call edits it again"; fi
    else P=$(PKIND=pr ghc pr create -R "$REPO" --head "$BR" --base main --title "$TPF" --body-file "$PBT" | num_of_url) && [ -n "$P" ] || gref "the branch $BR is made, but its pull request could not be: sh checks/github.sh spec-publish again makes it"; fi
    twlog "spec-published pr=$P export=$E12 path=$SP stamp=${SS:--} at=$(now)${WS:+ words=\"$WQ\"}"; [ -z "$EDL" ] || echo "ViD github: replaces files edited in $SP: $EDL"
    # FP-P1 F-42: a ticket made now, in the same call one more commit, the same tree and parent with the trailer, and ViD's own branch
    # moved to it (forced). If that fails the publish stands as made, said in one line: nothing owed, nothing retried, never finished later
    # BL2-3 §5: and the pull request's body given each pr trailer rule's line first (one pr edit), the commit carrying the commit's
    TRL=''; if [ -z "$I" ]; then spticket "$P"; spmsg "$I"; spbody "$I"
      { cmp -s "$PBT" "$W/pbf" || SPUB=yes ghc pr edit "$P" -R "$REPO" --body-file "$PBT" > /dev/null 2> "$W/gde"; } &&
      { PC=$(gd commits .sha) && [ -n "$PC" ] && printf '{"sha":"%s","force":true}\n' "$PC" > "$W/pj" && SPUB=yes ghc api -X PATCH "repos/$REPO/git/refs/heads/$BR" --input "$W/pj" --jq .ref > /dev/null 2> "$W/gde"; } ||
        { rm -f "$W/gfail"; TRL=$(sptrl "$I"); }; fi
    echo "ViD github: the export $E12 published into $SP: pull request #$P, ticket #$I"; [ -z "$TRL" ] || echo "$TRL"; spreplace "$P"; spok; exit 0 ;;
  decide-blocked)   # v0.26.10.24.6 (R2): prints blocked when the issue or the pull request carries the label; a label it cannot read is refused
    tw; [ -n "${1:-}" ] && [ -n "${2:-}" ] || usage; L=$(ghc issue view "$1" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))') || gref "the labels of #$1 could not be read"
    M=$(ghc pr view "$2" -R "$REPO" --json labels --jq '[.labels[].name] | join(",")') || gref "the labels of pull request $2 could not be read"
    [ -z "$(blkl "$(printf %s "$L" | cut -f2),$M" "$PFX")" ] || echo blocked; exit 0 ;;   # FB-5 B1.1

  ask-reads)   # call-cost part 8 (§8.2): ask-reads <folder> [body <pr>]… [blocked <issue> <pr>], read only: an ask's reads in one process,
    # one sign-in (decide.sh decide's): each pull request's description into <folder>/body-<pr>, as pr-body prints it; the blocked label's
    # word into <folder>/blocked, as decide-blocked prints it (blocked, or nothing). A read that fails leaves <folder>/fail-body-<pr> or
    # fail-blocked, gh's words and the refusal pr-body or decide-blocked gives, and the rest is read; with one failed, the sign-in checked
    # once, as a refusal checks it (gref)
    tw; AD=${1:-}; [ -d "$AD" ] || usage; shift; AF=''
    while [ $# -gt 0 ]; do case $1 in
        body) [ $# -ge 2 ] || usage; P=$2; shift 2; case $P in ''|*[!0-9]*) usage ;; esac
          ghc pr view "$P" -R "$REPO" --json body --jq .body > "$AD/body-$P" 2> "$W/e" || { rm -f "$AD/body-$P"; { cat "$W/e"; echo "ViD github: refused — the description of pull request $P could not be read"; } > "$AD/fail-body-$P"; AF=1; } ;;
        blocked) [ $# -ge 3 ] || usage; N=$2; P=$3; shift 3
          if BI=$(ghc issue view "$N" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))' 2> "$W/e"); then
            if BP=$(ghc pr view "$P" -R "$REPO" --json labels --jq '[.labels[].name] | join(",")' 2> "$W/e"); then
              { [ -z "$(blkl "$(printf %s "$BI" | cut -f2),$BP" "$PFX")" ] || echo blocked; } > "$AD/blocked"
            else { cat "$W/e"; echo "ViD github: refused — the labels of pull request $P could not be read"; } > "$AD/fail-blocked"; AF=1; fi
          else { cat "$W/e"; echo "ViD github: refused — the labels of #$N could not be read"; } > "$AD/fail-blocked"; AF=1; fi ;;
        *) usage ;; esac; done
    [ -z "$AF" ] || { [ ! -f "$W/netfail" ] || signnow; [ ! -f "$W/signout" ] || signref; }; exit 0 ;;

  pr-body)   # 0.26.10.29.5 (DP-1 R2, R8): the pull request's description, whole; a description that cannot be read is refused, never empty
    tw; [ -n "${1:-}" ] || usage; ghc pr view "$1" -R "$REPO" --json body --jq .body || gref "the description of pull request $1 could not be read"; exit 0 ;;

  spec-stamp)   # GM-4 K13: read only. With layout: one and spec-stamp:, the stamp file <spec-path>/<spec-stamp> (spec-path: read as
    # docs/specs while missing) on the code repository's main, its first line printed: the export commit a publish into the folder
    # set it to, ViD's or one by hand. Nothing printed, exit 0, with no stamp key, no main or no such file; a read that fails refuses.
    # It reads that one file alone, no file of the code
    tw; [ "$(twkey layout)" = one ] && [ -n "$(twkey spec-stamp)" ] || exit 0
    SPP=$(twkey spec-path); SPP=${SPP:-docs/specs}; SST=$(twkey spec-stamp); SPF=$SPP/${SST#"$SPP"/}   # the stamp read as spec-publish reads it, with or without the folder
    U=$(rurl "$REPO") || gref "no access to $REPO"
    SMN=$(gn git ls-remote "$U" refs/heads/main 2> /dev/null | cut -f1) || gref "$REPO's main could not be read"; [ -n "$SMN" ] || exit 0
    STAMPREAD=yes; SV=$(ghc api "repos/$REPO/contents/$SPF?ref=$SMN" --jq '.content | @base64d' 2> "$W/se") || { STAMPREAD=''; grep -q '404' "$W/se" && exit 0; sed 's/^/    /' "$W/se" >&2; gref "the stamp $SPF could not be read"; }; STAMPREAD=''
    printf '%s\n' "$SV" | sed -n '1s/[[:space:]]*$//p'; exit 0 ;;

  spec-folder)   # FB-4 B1: read only, in GitHub manual with layout: one alone. Main's commit; unmoved since the kept read, with its repository and
    # folder, no GET; else the folder's names and ids (fold), written whole to .vid/round/folder, an empty list when it is not there
    manual && [ "$(twkey layout)" = one ] || exit 0
    mkdir -p .vid/round; : > "$W/kept"; [ ! -f .vid/round/folder ] || mv -f .vid/round/folder "$W/kept"   # out until it is read
    tw; spdest; spplain || gref "spec-path: '$SP' is no folder inside the code repository (a plain path from its top)"
    spfail() { gref "$*"; }; U=$(rurl "$REPO") && [ -n "$U" ] && gn git ls-remote "$U" refs/heads/main > "$W/fm" 2> "$W/gde" || gref "the folder $SP could not be read: $REPO's main could not be read"
    SMN=$(cut -f1 "$W/fm"); [ -n "$SMN" ] || exit 0
    printf 'main\t%s\t%s\t%s\n' "$SMN" "$REPO" "$SP" > "$W/fo"
    if [ "$(sed -n 1p "$W/kept")" = "$(cat "$W/fo")" ]; then cp "$W/kept" "$W/fo"; else FOLDREAD=yes; fold "$SMN"; FOLDREAD=''; cat "$W/fold" >> "$W/fo"; fi
    put .vid/round/folder < "$W/fo" || gref "the folder's read could not be kept"; exit 0 ;;

  rules-read)   # BL2-3 §4: rules-read [<path>…], read only, GitHub manual alone: main's files that state the team's rules for ViD's posts
    # (rcand) and each path named, a file of main's tree, at most 30 of at most 256 KB, copied whole into .vid/tw/rules-src/ at their
    # paths, with the labels' names (@labels), main's branch rules (@branch-rules, `unread <GitHub's words>` when refused) and the files
    # left out (@left, `<id> TAB <path> TAB <why>`); the copy replaced whole, a read that fails leaving it as it was (exit 1). Prints
    # `rules-src TAB <path> TAB <id>`, `rules-src TAB @branch-rules TAB unread`, `rules-left TAB <path> TAB <why>`, with a record
    # `rules-same` or `rules-differ TAB <path>…` (rdiff) and a `rules-trailer TAB <why>` line for each trailer rule the publish
    # would refuse, then the round read's `rules-check-failed` lines (.vid/round/rules)
    manual || gref "rules-read reads the team's rules in GitHub manual alone: /vid mode manual"
    tw; for a; do case $a in ''|@*|-*) gref "'$a' is no path of the code repository's files" ;; esac; done
    RMN=$(sed -n 1p .vid/round/code-main 2>/dev/null); printf '%s' "$RMN" | grep -qE '^[0-9a-f]{40}$' || RMN=$(codemain) || gref "$REPO's main could not be read (git ls-remote)"
    printf '%s' "$RMN" | grep -qE '^[0-9a-f]{40}$' || gref "$REPO has no main yet: there are no team files to read"
    RULEREAD=yes; ghc api "repos/$REPO/git/trees/$RMN?recursive=1" --jq "$RTQ" > "$W/rt0" 2> "$W/e" < /dev/null || gref "main's files could not be listed: $(ghwhy "$W/e")"
    [ "$(head -n 1 "$W/rt0")" != truncated ] || gref "main holds more files than GitHub lists in one read: the rules cannot be read whole"
    tr -d '\r' < "$W/rt0" > "$W/rt"; rcand "$(rsp)" < "$W/rt" | LC_ALL=C sort -t "$(printf '\t')" -k2,2 > "$W/rc"
    for a; do awk -F'\t' -v p="$a" '$2 == p { print; f = 1 } END { exit !f }' "$W/rt" > "$W/ra" || gref "$a is no file of $REPO's main ($(printf %.12s "$RMN")): nothing read"
      grep -qxF "$(cat "$W/ra")" "$W/rc" || cat "$W/ra" >> "$W/rc"; done
    : > "$W/rk"; : > "$W/rl"; awk -F'\t' -v OFS='\t' -v K="$W/rk" -v LF="$W/rl" '{ if ($3 + 0 > 262144) print $1, $2, "larger than 256 KB" > LF; else if (++n > 30) print $1, $2, "past the 30 files a read takes" > LF; else print $1, $2 > K }' "$W/rc"
    mkdir -p "$W/src" .vid/tw; while IFS='	' read -r RI RP; do mkdir -p "$W/src/$(dirname "$RP")"
      RPE=$(renc "$RP"); ghc api "repos/$REPO/contents/$RPE?ref=$RMN" --jq .content > "$W/b64" 2> "$W/e" < /dev/null || gref "$RP could not be read: $(ghwhy "$W/e")"
      tr -d '\r\n' < "$W/b64" | base64 --decode > "$W/src/$RP" 2> "$W/e" || gref "$RP could not be read: GitHub's text did not decode"; done < "$W/rk"
    ghc label list -R "$REPO" --limit 10000 --json name --jq '.[].name' > "$W/src/@labels" 2> "$W/e" < /dev/null || gref "the labels could not be read: $(ghwhy "$W/e")"
    BRU=''; ghc api "repos/$REPO/rules/branches/main" > "$W/src/@branch-rules" 2> "$W/e" < /dev/null || { BRU=1; printf 'unread %s\n' "$(ghwhy "$W/e")" > "$W/src/@branch-rules"; }
    RULEREAD=''; cp "$W/rl" "$W/src/@left"; putd .vid/tw/rules-src "$W/src" || gref "the copy could not be kept in .vid/tw/rules-src"
    awk -F'\t' '{ print "rules-src\t" $2 "\t" $1 }' "$W/rk"; [ -z "$BRU" ] || printf 'rules-src\t@branch-rules\tunread\n'; awk -F'\t' '{ print "rules-left\t" $2 "\t" $3 }' "$W/rl"
    if [ -f .vid/tw/post-rules ]; then rdiff "$W/rt" > "$W/rd"; if [ -s "$W/rd" ]; then printf 'rules-differ\t%s\n' "$(paste -sd '\t' "$W/rd")"; else echo rules-same; fi
      # a trailer rule the publish would refuse (recorded without the team's line, or not fitting it): `rules-trailer TAB <why>`
      for _tp in 'trailer pr' 'trailer commit' 'first-line pr'; do sh "$HERE/post-rules.sh" "${_tp% *}" "${_tp#* }" '{issue}' > "$W/ptc" 2>&1 || awk '{ print "rules-trailer\t" $0 }' "$W/ptc"; done; fi
    grep '^rules-check-failed	' .vid/round/rules 2>/dev/null; exit 0 ;;

  record-read)   # IR I1: record-read <link>, read only; every file read before anything is printed, so a failed read prints nothing
    [ $# -eq 1 ] || usage; N=''
    # at the top of ViD's repository, as the ticket writer's subcommands, so the mode is read and never fails open
    [ -f .vid/RUN-STATE.md ] || gref "record-read runs at the top of ViD's repository (no .vid/RUN-STATE.md here), where its mode is read"
    if manual; then gref "in GitHub manual ViD reads no file of the team's repositories: a record reaches ViD as the owner's copy, committed in ViD's repository, and is named by its path there"; fi
    NM='[A-Za-z0-9._-]+'
    # a blob link's path holds no ? and no #: a line permalink (?plain=1#L12) names a part of a file, and is refused
    if printf '%s\n' "$1" | grep -qE "^https://github\.com/$NM/$NM/blob/[0-9a-f]{40}/[^?#]+\$"; then
      RR=$(printf '%s\n' "$1" | sed -E 's#^https://github\.com/([^/]+/[^/]+)/blob/.*#\1#'); H=$(printf '%s\n' "$1" | sed -E 's#^https://github\.com/[^/]+/[^/]+/blob/([0-9a-f]{40})/.*#\1#')
      printf '%s\n' "$1" | sed -E 's#^https://github\.com/[^/]+/[^/]+/blob/[0-9a-f]{40}/##' > "$W/rf"; auth; RECREAD=yes
    elif printf '%s\n' "$1" | grep -qE "^https://github\.com/$NM/$NM/pull/[0-9]+/?\$"; then
      RR=$(printf '%s\n' "$1" | sed -E 's#^https://github\.com/([^/]+/[^/]+)/pull/.*#\1#'); N=$(printf '%s\n' "$1" | sed -E 's#^.*/pull/([0-9]+)/?$#\1#'); auth; RECREAD=yes
      H=$(ghc api "repos/$RR/pulls/$N" --jq .head.sha 2> "$W/e") || gref "pull request $N of $RR could not be read: $(tail -n 1 "$W/e")"
      printf '%s\n' "$H" | grep -qxE '[0-9a-f]{40}' || gref "pull request $N of $RR gave no head commit"
      ghc api "repos/$RR/pulls/$N/files" --paginate --jq '.[] | select(.status != "removed") | .filename' > "$W/pf" 2> "$W/e" || gref "the files of pull request $N could not be read: $(tail -n 1 "$W/e")"
      grep -iE '[.](md|markdown)$' "$W/pf" | LC_ALL=C sort -u > "$W/rf" || :
      [ -s "$W/rf" ] || gref "pull request $N of $RR changes no Markdown file at its head"
    else gref "not a record's link: give a blob link at a commit (https://github.com/<owner>/<repo>/blob/<40-hex sha>/<path>) or a pull request (https://github.com/<owner>/<repo>/pull/<n>)"; fi
    # a pull request's names are raw, so each is encoded for the address; a blob link's path is in the link's own form already.
    # Each name read a line at a time, never expanded as a pattern
    k=0; while IFS= read -r p; do k=$((k + 1)); q=$p; [ -z "${N:-}" ] || q=$(printf '%s' "$p" | sed 's/%/%25/g; s/ /%20/g; s/#/%23/g; s/?/%3F/g')
      ghc api "repos/$RR/contents/$q?ref=$H" --jq '.content | @base64d' > "$W/rt.$k" 2> "$W/e" < /dev/null || gref "$p at $H could not be read: $(tail -n 1 "$W/e")"; printf '%s\n' "$q" > "$W/rq.$k"; done < "$W/rf"
    j=0; while [ "$j" -lt "$k" ]; do j=$((j + 1)); echo "record: https://github.com/$RR/blob/$H/$(cat "$W/rq.$j")"; cat "$W/rt.$j"; done; exit 0 ;;

  decide-post)   # v0.26.10.24.6 (R2): the decision, a comment on the pull request
    tw; [ -n "${1:-}" ] && [ -f "${2:-}" ] || usage; ghc pr comment "$1" -R "$REPO" --body-file "$2" > /dev/null || gref "the decision on pull request $1 could not be posted"; exit 0 ;;

  results-fetch)   # v0.26.10.24.5 (R2): .vid/code, the local copy checks/results.sh reads: every head and vid-results/* branch; 0.26.10.28.4: no file of the code
    prog now "fetching the team's reports"   # FB-3 D2
    tw; U=$(rurl "$REPO" 2>/dev/null) && [ -n "$U" ] || gref "no access to $REPO: gh repo view $REPO failed"
    # 0.26.10.28.1 (stage 9 R5, S5): a working clone there (the first ticket mode's) is moved aside, and the bare copy cloned
    if [ -d .vid/code/.git ]; then CO=.vid/code.old-$(date -u '+%Y%m%dT%H%M%SZ'); mv .vid/code "$CO" || gref ".vid/code, a working clone, could not be moved aside"; echo "ViD github: .vid/code was a working clone — moved aside to $CO; the bare copy is cloned in its place"; fi
    # 0.26.10.28.4 (9.3 R5, M5): .vid/code holds no file of DevAgent's code. The reports: each vid-results/* branch's own folder alone (FB-3 A2,
    # below). DevAgent's commits: every other branch and pull-request head with no tree (--filter=tree:0), through a
    # promisor remote whose address is never stored, so nothing is fetched later; HEAD unborn, so no attributes are read from a code tree. At every fetch:
    # what no ref reaches is dropped, then the proof (nothing but the reports' trees and files, the empty tree aside; each report its folder alone), else
    # .vid/code is removed and the fetch refused. A copy in the earlier, full form is replaced
    xref() { rm -rf .vid/code; gref "the fetch brought DevAgent's files ($1); ViD keeps none. .vid/code removed, nothing fetched."; }
    if [ -d .vid/code ] && [ "$(cg config extensions.partialClone 2>/dev/null)" != vid-commits ]; then rm -rf .vid/code; echo "ViD github: .vid/code held DevAgent's files, the earlier form — replaced by a copy that holds none"; fi
    [ -d .vid/code ] || { git init -q --bare .vid/code && cg config core.repositoryformatversion 1 && cg config extensions.partialClone vid-commits; } || { rm -rf .vid/code; gref ".vid/code could not be made"; }
    cg symbolic-ref HEAD refs/vid/none || gref ".vid/code's HEAD could not be set"   # unborn, outside both fetches' refs
    LR=$(gn git ls-remote "$U" 'refs/heads/vid-results/*' 2>/dev/null) || gref "$REPO's reports could not be listed (git ls-remote)"   # whole: a branch ending in vid-results/… is no report
    # FB-3 A2: of a report branch its own folder alone is read and fetched, whatever else the branch holds. GitHub names that folder's tree (one
    # read-only graphql query of 50 branches; nothing of the rest is named or sent), that tree alone is fetched, and the branch's ref here is a
    # parentless commit of ViD's holding the folder alone, at the branch's commit's time, its message `vid-report: <the branch's commit>`; a branch
    # whose ref says its commit already is not asked for. A branch with no such folder is left out, its line in .vid/round/reports-skipped (id,
    # commit, author, date, why; tab), asked again at each fetch. A read GitHub fails is the call refused, the copy and the list as they were
    ownrefs || gref "ViD's own reviews could not be put into .vid/code"; mkdir -p .vid/round; : > "$W/sk"; : > "$W/got"
    printf '%s\n' "$LR" | awk '$2 ~ /^refs\/heads\/vid-results\// { sub(/^refs\/heads\/vid-results\//, "", $2); print $1 "\t" $2 }' > "$W/lr"
    cg for-each-ref --format='%(refname:lstrip=3) %(contents:subject)' refs/heads/vid-results/ | awk -v OFS='\t' '$2 == "vid-report:" { print $1, $3 }' > "$W/here"
    # an id is any plain character git allows in a branch's last part but the double quote (graphql's, and git's own quoting of a name)
    LC_ALL=C awk -F'\t' -v OFS='\t' -v H="$W/here" -v O="$W/own" -v SK="$W/sk" 'BEGIN { while ((getline l < H) > 0) { split(l, x, "\t"); C[x[1]] = x[2] } while ((getline l < O) > 0) OW[l] = 1 } $2 in OW { next }
      $2 !~ /^[!#-~]+$/ || index($2, "/") { print $2, $1, "-", "-", "its name holds " (index($2, "/") ? "a slash after vid-results/" : "a double quote, or a letter past plain text") ", so it is pushed again under a plain name" > SK; next } C[$2] != $1 { print $1, $2 }' "$W/lr" > "$W/ask"
    RESREAD=yes; split -l 50 "$W/ask" "$W/ask." 2>/dev/null || :; for f in "$W"/ask.??*; do [ -s "$f" ] || continue
      Q=$(awk -F'\t' -v o="${REPO%%/*}" -v n="${REPO#*/}" 'BEGIN { printf "query { repository(owner: \"%s\", name: \"%s\") {", o, n } { printf " c%d: object(oid: \"%s\") { oid ... on Commit { committedDate author { name } } } f%d: object(expression: \"%s:%s\") { __typename oid }", NR, $1, NR, $1, $2 } END { print " } }" }' "$f")
      ghc api graphql -f query="$Q" --jq '.data.repository | to_entries[] | [.key, (.value.__typename // "-"), (.value.oid // "-"), (.value.committedDate // "-"), (.value.author.name // "-")] | @tsv' > "$W/gq" 2> "$W/e" || gref "$REPO's reports could not be read: $(ghwhy "$W/e")"
      [ "$(grep -c . "$W/gq")" = $(($(grep -c . "$f") * 2)) ] || gref "$REPO's reports could not be read: the reply is not whole"
      awk -F'\t' -v OFS='\t' -v SK="$W/sk" -v A="$f" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); c[++n] = x[1]; id[n] = x[2] } } { k = substr($1, 2) + 0; if ($1 ~ /^c/) { o[k] = $3; d[k] = $4; a[k] = $5 } else { t[k] = $2; f[k] = $3 } }
        END { for (k = 1; k <= n; k++) if (o[k] != c[k] || d[k] == "-") { print id[k]; exit 3 }
          for (k = 1; k <= n; k++) if (t[k] == "Tree") print c[k], id[k], f[k], d[k]; else print id[k], c[k], a[k], d[k], (t[k] == "-" ? "it has no folder " id[k] : id[k] " is a file there, not a folder") >> SK }' "$W/gq" > "$W/g1" || gref "$REPO's reports could not be read: $(tail -n 1 "$W/g1") is listed, its commit not there"
      cat "$W/g1" >> "$W/got"; done; RESREAD=''
    # the folders by their trees' own ids; noop, so no commit held here is taken as holding files that are not here
    [ ! -s "$W/got" ] || gn cg -c fetch.negotiationAlgorithm=noop fetch -q --no-tags --no-write-fetch-head "$U" $(cut -f3 "$W/got" | sort -u) 2>/dev/null || gref "$REPO's reports could not be fetched into .vid/code"
    gn cg -c remote.vid-commits.url="$U" fetch -q --no-tags --filter=tree:0 vid-commits '+refs/heads/*:refs/heads/*' '^refs/heads/vid-results/*' '+refs/pull/*/head:refs/pull/*/head' 2>/dev/null || gref "$REPO's commits could not be fetched into .vid/code"
    # CALL-COST §8.2 (part 8): the new reports in one batch each — their trees (mktree), their times (rev-parse), their commits (hash-object),
    # every ref moved or dropped (update-ref); a time not in GitHub's form (Z or ±hh:mm) has its commit made alone, as before
    : > "$W/upd"; if [ -s "$W/got" ]; then
      awk -F'\t' '{ printf "040000 tree %s\t%s\n\n", $3, $2 }' "$W/got" | cg mktree --missing --batch > "$W/gt" 2>/dev/null && [ "$(grep -c . "$W/gt")" = "$(grep -c . "$W/got")" ] || gref "the reports could not be kept in .vid/code"
      cg rev-parse $(cut -f4 "$W/got" | sed 's/^/--since=/') > "$W/gs" 2>/dev/null && [ "$(grep -c '^--max-age=' "$W/gs")" = "$(grep -c . "$W/got")" ] || gref "the reports could not be kept in .vid/code: a time not read"
      mkdir -p "$W/cm"; paste "$W/got" "$W/gt" "$W/gs" | awk -F'\t' -v C="$W/cm" '{ z = $4; o = ""; if (z ~ /Z$/) o = "+0000"; else if (z ~ /[+-][0-9][0-9]:[0-9][0-9]$/) { o = substr(z, length(z) - 5); sub(/:/, "", o) }
        e = $6; sub(/^--max-age=/, "", e); f = C "/" NR; if (o == "") { print $2 "\t-\t" $5 "\t" $4 "\t" $1; next }
        printf "tree %s\nauthor ViD <vid@export.invalid> %s %s\ncommitter ViD <vid@export.invalid> %s %s\n\nvid-report: %s\n", $5, e, o, e, o, $1 > f; close(f); print $2 "\t" f }' > "$W/gc"
      awk -F'\t' '$2 != "-" { print $2 }' "$W/gc" | cg hash-object -w -t commit --stdin-paths > "$W/gh" 2>/dev/null || gref "the reports could not be kept in .vid/code"
      awk -F'\t' -v H="$W/gh" '$2 != "-" { getline n < H; print "update refs/heads/vid-results/" $1 " " n }' "$W/gc" > "$W/upd"
      awk -F'\t' '$2 == "-"' "$W/gc" > "$W/gx"
      while IFS="$(printf '\t')" read -r i _ t d c <&4; do n=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_AUTHOR_DATE="$d" GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid GIT_COMMITTER_DATE="$d" cg commit-tree "$t" -m "vid-report: $c") || gref "the report $i could not be kept in .vid/code"; echo "update refs/heads/vid-results/$i $n" >> "$W/upd"; done 4< "$W/gx"
    fi
    cut -f1 "$W/sk" | sed 's|^|delete refs/heads/vid-results/|' >> "$W/upd"
    [ ! -s "$W/upd" ] || cg update-ref --stdin < "$W/upd" 2>/dev/null || gref "the reports could not be kept in .vid/code"
    # each report its folder alone; what no ref reaches dropped; then each report read whole, and nothing present that no report holds
    # (CALL-COST §8.2, part 8: each report's folder read in one git process, diff-tree from the empty tree)
    E=$(git hash-object -t tree /dev/null)
    cg for-each-ref --format='%(refname)' refs/heads/vid-results/ > "$W/rr"
    cg for-each-ref --format='%(refname:lstrip=3)%09%(tree)' refs/heads/vid-results/ > "$W/rt"
    awk -F'\t' -v E="$E" '$2 != "" { print E " " $2 }' "$W/rt" | cg diff-tree --stdin > "$W/rl" 2>/dev/null || xref "a report's folder that could not be read"
    awk -F'\t' -v L="$W/rl" 'BEGIN { while ((getline l < L) > 0) { if (l ~ /^:/) { n[k]++; split(l, x, "\t"); split(x[1], y, " "); if (y[2] != "040000") bad[k] = 1; nm[k] = x[2] } else k++ } }
      { q++; if ($2 == "" || n[q] != 1 || bad[q] || nm[q] != $1) { print $1; exit 1 } }' "$W/rt" > "$W/rb" || xref "refs/heads/vid-results/$(cat "$W/rb") holds more than its folder, or not whole"
    # no tag: none is fetched, and any an earlier copy took goes, so nothing keeps an old report's files; HEAD stays unborn
    # a pull-request head whose tree is here is a report's commit, kept only by that ref: dropped, as a tag is, so no old report's files stay
    cg for-each-ref --format='%(refname)' refs/pull/ > "$W/pr"; : > "$W/upd"
    [ ! -s "$W/pr" ] || sed 's/$/^{tree}/' "$W/pr" | cg cat-file --batch-check='%(objecttype)' 2>/dev/null | paste "$W/pr" - | awk -F'\t' '$2 == "tree" { print "delete " $1 }' >> "$W/upd"
    cg for-each-ref --format='delete %(refname)' refs/tags/ >> "$W/upd"
    [ ! -s "$W/upd" ] || cg update-ref --stdin < "$W/upd" 2>/dev/null || :; ! cg rev-parse -q --verify HEAD > /dev/null 2>&1 || xref 'HEAD names a commit'
    # gcp, the copy made smaller (no bitmap: a copy with no code has no full closure); the proof, every tree and file here that no report holds
    gcp() { cg -c gc.reflogExpire=now -c gc.reflogExpireUnreachable=now -c repack.writeBitmaps=false gc -q --prune=now 2>/dev/null || xref 'a copy that could not be checked whole'; }
    proof() { cg cat-file --batch-all-objects --batch-check='%(objectname) %(objecttype)' 2>/dev/null | awk '$2 == "tree" || $2 == "blob" { print $1 }' | sort > "$W/have"
      : > "$W/rep"; [ ! -s "$W/rr" ] || { cg rev-list --objects --stdin < "$W/rr" > "$W/ro" 2>/dev/null || xref 'a report that could not be read whole'; cut -d' ' -f1 "$W/ro" | sort -u > "$W/rep"; }
      X=$(comm -23 "$W/have" "$W/rep" | grep -vx "$E" | head -n 1 || true); }
    # CALL-COST §8.2 (part 8): gc only at 1,000 loose objects or more, or once the proof finds an object no report holds (an old report's,
    # which no ref reaches now), and the proof made again after it; so a fetch that changed no report runs none
    LO=$(cg count-objects 2>/dev/null | awk '{ print $1 + 0 }'); [ "${LO:-0}" -lt 1000 ] || gcp
    proof; [ -z "$X" ] || { gcp; proof; }
    # FB-3 A2: git keeps what a promised commit names once it was held here (a pull request opened on a report's own branch), so the copy is
    # made again once, from nothing; a stray object there too is the refusal
    if [ -n "$X" ] && [ -z "${VID_REFETCH:-}" ]; then rm -rf .vid/code; VID_REFETCH=1 sh "$HERE/github.sh" results-fetch; exit $?; fi
    if [ -n "$X" ]; then XR=$(cg for-each-ref --format='%(refname)' refs/heads/ refs/pull/ | grep -v '^refs/heads/vid-results/' | while read -r r; do cg rev-list --objects --missing=allow-any "$r" 2>/dev/null | grep -q "^$X" && { echo "$r"; break; }; done)
      xref "${XR:-an object no report holds, $X}"; fi
    if [ ! -s "$W/sk" ]; then rm -f .vid/round/reports-skipped; else sort "$W/sk" | put .vid/round/reports-skipped; fi || gref 'the list of report branches left out could not be written'
    echo "ViD github: results fetched from $REPO into .vid/code, the reports and the commits, no file of the code"; exit 0 ;;

  pr-files)   # FB-3 A1.4: printed straight from gh; nothing of it is kept in a file or a folder of ViD's
    case ${1:-} in ''|*[!0-9]*) usage ;; esac; [ $# -le 2 ] || usage; tw; PRREAD=yes
    if [ $# -eq 1 ]; then Q='.[] | [.filename, .status, .additions, .deletions, (.previous_filename // "-"), (if .patch then "patch" else "none" end)] | @tsv'
    else Q=$(printf '%s' "$2" | sed 's/\\/\\\\/g; s/"/\\"/g'); Q='.[] | select(.filename == "'"$Q"'") | ([.status, .additions, .deletions, (.previous_filename // "-"), (if .patch then "patch" else "none" end)] | @tsv), (.patch // empty)'; fi
    ghc api "repos/$REPO/pulls/$1/files?per_page=100" --paginate --jq "$Q" 2> "$W/e" || gref "pull request $1's files could not be read: $(ghwhy "$W/e")"; exit 0 ;;

  closing-prs)   # FB-3 A1.4: GitHub's closing references of a ticket and its sub-issues
    [ $# -ge 1 ] || usage; for n in "$@"; do case $n in ''|*[!0-9]*) usage ;; esac; done; tw; RESREAD=yes; printf '%s\n' "$@" | sort -un > "$W/cn"; split -l 50 "$W/cn" "$W/cn."
    J='.data.repository | to_entries[] | .value | .number as $n | .closedByPullRequestsReferences.nodes[] | select(.merged and ((.repository.nameWithOwner | ascii_downcase) == ("'"$REPO"'" | ascii_downcase))) | [$n, .number, (.mergeCommit.oid // "-")] | @tsv'
    for f in "$W"/cn.??*; do while [ -s "$f" ]; do
      Q=$(awk -v o="${REPO%%/*}" -v n="${REPO#*/}" 'BEGIN { printf "query { repository(owner: \"%s\", name: \"%s\") {", o, n } { printf " i%d: issue(number: %s) { number closedByPullRequestsReferences(first: 100, includeClosedPrs: true) { nodes { number merged mergeCommit { oid } repository { nameWithOwner } } } }", NR, $1 } END { print " } }" }' "$f")
      ! ghc api graphql -f query="$Q" --jq "$J" > "$W/cq" 2> "$W/e" || { cat "$W/cq"; break; }
      grep -oE 'Could not resolve to an Issue with the number of [0-9]+' "$W/e" | grep -oE '[0-9]+$' | sort -u > "$W/cx"; [ -s "$W/cx" ] || gref "the pull requests closing the issues could not be read: $(ghwhy "$W/e")"
      grep -vxFf "$W/cx" "$f" > "$W/cy" || :; [ "$(grep -c . "$W/cy")" -lt "$(grep -c . "$f")" ] || gref "the pull requests closing the issues could not be read: $(ghwhy "$W/e")"; mv "$W/cy" "$f"; done; done; exit 0 ;;

  own-refs)   # FB-3 A1.4: ViD's own reviews (.vid/decide/review/) as the reports they are in .vid/code (ownrefs); no GitHub. What a review's record runs
    [ -f .vid/RUN-STATE.md ] || gref "run it at the top of ViD's repository"; ownrefs || gref "ViD's own reviews could not be put into .vid/code"; exit 0 ;;

  probe)   # CALL-COST §5.4 (part 8): the wait's change probe (above), read only; the sign-in taken as good, checked when a call fails
    [ $# -eq 0 ] || usage; NOAUTH=yes; tw
    pitem > "$W/pb" 2> "$W/e" || gref "the newest change on GitHub could not be read: $(ghwhy "$W/e")"
    CU=$(sed -n "s|^$REPO ||p" .vid/round/code-url 2>/dev/null | head -n 1); [ -n "$CU" ] || { CU=$(rurl "$REPO") && [ -n "$CU" ] || gref "no access to $REPO: gh repo view $REPO failed"; mkdir -p .vid/round; echo "$REPO $CU" > .vid/round/code-url; }
    gn git ls-remote --heads "$CU" > "$W/pl" 2> "$W/e" || gref "the code repository's branches could not be read (git ls-remote): $(ghwhy "$W/e")"
    pkey "$W/pl" >> "$W/pb"
    # the hub's main, the wait's one hub GET (round.sh htick_'s, EC-4.4); one that fails gives no line, and the wait keeps the last main
    if [ -n "$HUB" ]; then HUBLIST=yes; M=$(ghc api "repos/$HUB/commits/main" --jq .sha 2> /dev/null) || M=''; HUBLIST=''
      [ ${#M} -ne 40 ] || case $M in *[!0-9a-f]*) ;; *) printf 'hub\t%s\n' "$M" >> "$W/pb" ;; esac; fi
    # the home's newest change, handed in, answered or closed: one GET a tick, and none with no home in use
    if homeof; then ( SPC=$HM; PROBEREAD=yes; ghc api "repos/$HM/issues?$PROBEQ" --jq '.[0] | ["home", ((.number // "") | tostring), (.updated_at // "")] | @tsv' ) >> "$W/pb" 2> /dev/null || :; fi
    cat "$W/pb"; exit 0 ;;
  round-read)   # v0.26.10.25.1 (R3): one read a tick, whatever the count. Tab-separated: open <p> <ticket> <head> <draft> <labels> <newest decide at the head> <newest decision there> <updated>, the two by comment; merged <p> <ticket> <head> <merge>; issue <n> <labels> <comment heads, \001 between> <updated>; main <the code repository's main> (v0.26.10.28.2); result <report id> <its commit>, a line a vid-results/* branch (v0.26.10.28.6)
    # GM-4 F3: round-read --bodies, the one read with the ticket bodies, sub-issues and assignees (phase 1's next-read, GM-1 S6, moved in),
    # read only, tab-separated: the round read (these lines, a failure of it one `unread round - <gh's words>` line); `ticket <n> <state>
    # <assignees> <created at>` and `body <n> <line>` for each ticket the log publishes and does not withdraw; `sub <ticket> <parent> <child>
    # <state> <assignees> <title>[ <the test ids its body names>]` (SP-F75) for each sub-issue under one, at every depth, breadth first; `assigned <n> <labels> <comment first lines,
    # \001 between> <title>` and `abody <n> <line>` for each open issue assigned to the owner (gh's @me); FP-P1 F-44: `review <p> <author> <the owner's
    # newest review state, or -> <title>` for each open pull request asking the owner's review (gh's review-requested:@me); FB-6 A1.1: and an `issue` line for each such
    # ticket closed as completed and not accepted (.vid/decide/merges), `unread closed <n> …` when its view fails. An empty list is `-`. A read that
    # fails is `unread <part> <n or -> <gh's words>`, and the rest is read: it never stops the call. round.sh read gives it in GitHub manual
    # FB-5 C2: an `open` line ends with the pull request's comments' first lines and its author; and for each open pull request that is a
    # logged publish (pubprs) or, in GitHub manual, the owner's own, one `pr view` and, tab-separated: `publish <n> push <author> <its newest
    # commit's time>`; `publish <n> state <who> <CHANGES_REQUESTED|APPROVED> <when> <before|after>`, each person's newest as GitHub
    # holds it, a dismissed one none, `after` when it came after that commit and the author's or the viewer's newest answer (a comment or a
    # comment review); `publish <n> said <who> <when> <first line>`, the comments and comment reviews of others after both; newest first. A view
    # that fails is `publish <n> unread <gh's words>`, never an `unread` line: the read is whole. The words are lib.sh pubwords'
    # CALL-COST §5.1 (part 2): one sign-in check (tw) and the round read in this process, no second read of its own; the published
    # tickets, their sub-issues, the assigned issues' bodies and the viewed pull requests in the form rfdec gives: new, batched (gqall,
    # a query a level of the trees, the leaves never read); old, a view and a GET each, as before; check, the project's one check of
    # the form (rfcmp): the batched read, then today's, then the batched again, the read going on with today's. One progress update at
    # the tickets' start, one at their end. §5.3: --bodies with VID_READ_TICKETS, inside a /vid next call that has made its read, the
    # scoped read (rscope)
    case ${1:-} in '') ;; --bodies|--watch) [ $# -eq 1 ] || usage ;; *) usage ;; esac   # EW-4.1: --watch, the round read and then the watch read
    tw; ME=$(ghme); rfdec "${1:-}"; GQF1=''; GQF2=''; : > "$W/none"; : > "$W/rwhy"
    if [ "${1:-}" = --bodies ] && rscope_ok; then rscope; exit 0; fi
    BOD=''; RRF=''; [ "${1:-}" != --bodies ] || BOD=1
    [ "${1:-}" != --watch ] || pitem > "$W/pbi" 2> /dev/null || rm -f "$W/pbi"   # CALL-COST §5.4 (part 8): the probe's GET first
    # READ-DELTA: the read of what changed (dread), else whole, GitHub's counts and newest update read first (dk) to keep it for the next
    if dread; then cat "$W/dout"; if [ -z "$BOD" ]; then [ "${1:-}" != --watch ] || { pbase; wread; }; else rulesq "$W/p1"; wread; fi; exit 0; fi
    WST=$(date +%s); [ -n "$DKF" ] || [ "$RFM" != new ] || dk "$W/dk0" || :
    if [ -n "$BOD" ]; then ( plists ) > "$W/p1" 2> "$W/e" || { un round - > "$W/p1"; RRF=1; }
      awk '$1 == "published" { p[$2] = 1 } $1 == "withdrawn" { delete p[$2] } END { for (n in p) print n }' .vid/tw/log 2>/dev/null | sort -n > "$W/pn"
      prog now "reading $(grep -c . "$W/pn") tickets"   # FB-3 D2
    else plists > "$W/p1"; fi
    # rpart <old|new> <tag>: the parts the form changes, each in $W/<tag>.<part>: v the publish lines, tk the tickets', sb the sub-issues',
    # as the assigned issues'. READ-DELTA: rpartk, the new form's with the tickets the read before holds closed and accepted since (dack)
    # not read again, their lines the read before's
    rpart() { GQF=''; if [ -n "$RRF" ]; then : > "$W/$2.v"; else pviews "$1" "$W/$2.v"; fi; [ -n "$BOD" ] || return 0
      if [ "$1" = new ]; then tkn "$W/pn" "$W/p1" "$W/$2.tk"; else tko "$W/pn" "$W/p1" "$W/$2.tk"; fi; bfs "$W/pn" "$W/none" "$W/$2.sb" "$1"; asg "$1" "$W/$2.as"; }
    rpartk() { GQF=''; if [ -n "$RRF" ]; then : > "$W/o.v"; else pviews new "$W/o.v"; fi
      tkn "$W/pr" "$W/p1" "$W/tk"; bfs "$W/pr" "$W/pk" "$W/sb" new; dtick "$W/pr" "$W/tk" "$W/p1" > "$W/o.tk"; smerge "$W/pk" "$W/sb" > "$W/o.sb"; asg new "$W/o.as"; }
    case $RFM in new) if [ -n "$BOD" ] && dack; then rpartk; else rpart new o; fi ;; old) rpart old o ;;
      *) rpart new b1; GQF1=$GQF; rpart old o; rpart new b2; GQF2=$GQF; [ -z "$RRF" ] || { GQF1=1; printf 'the round read failed: %s\n' "$(cut -f4 "$W/p1" | head -n 1)" >> "$W/rwhy"; }
        for t in b1 o b2; do cat "$W/$t.v" "$W/$t.tk" "$W/$t.sb" "$W/$t.as" > "$W/$t.all" 2> /dev/null || :; done
        rfcmp "$W/b1.all" "$W/o.all" "$W/b2.all"; rfrec ;; esac
    { cat "$W/p1" "$W/o.v"; [ -n "$RRF" ] || ( ptail ); [ -z "$BOD" ] || { cat "$W/o.tk" "$W/o.sb" "$W/o.as"; rvread; }; } > "$W/wout"; cat "$W/wout"
    if [ "$RFM" = new ] && [ -z "$RRF" ]; then cut -f1,2 "$W/o" > "$W/wh"; if [ -n "$BOD" ]; then sort -un "$W/ncn" > "$W/wtc"; else : > "$W/wtc"; fi
      awk -F'\t' -v OFS='\t' '$1 == "open" { print $2, $9 } $1 == "issue" && !t { print $2, $5 } $1 !~ /^(open|merged|issue)$/ { t = 1 }' "$W/wout" > "$W/wsn"; dsave "$W/wout" "$WST" "$W/wh" "$W/wtc" "$W/wsn"; fi
    if [ -z "$BOD" ]; then [ "${1:-}" != --watch ] || { pbase; wread; }; exit 0; fi
    prog now "$(grep -c . "$W/pn") tickets read"; rulesq "$W/p1"; wread; exit 0 ;;   # FB-3 D2; EW-4.1: GitHub manual's one read takes the watch read too; BL2-3 §7: and the rules' comparison   # EW-4.1: GitHub manual's one read takes the watch read too; BL2-3 §7: and the rules' comparison
  # DEC-2: look-read <UTC time>: what was written or changed on GitHub at or after that time, read only, for checks/look.sh: `me <login>`; `item <n>
  # <issue|pr> <state> <author> <User|Bot|…> <created> <its assignees, commas around each> <link> <title> <body>` for each issue and pull request
  # updated since; `said <n> <author> <type> <time> <link> <words>` for each comment, and each review and review comment of those pull requests
  # (asked 25 a query; GitHub gives the last 100 reviews of each, and the first 100 comments of a review); tab-separated, a text on one line as jq's @tsv writes it. Two GETs, and a
  # query only when a pull request changed. A read that fails refuses the whole
  look-read) [ $# -eq 1 ] && printf '%s\n' "$1" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' || usage; tw; ME=$(ghme); [ -n "$ME" ] || gref 'GitHub did not say which login is signed in'
    _dr=0; DELTAREAD=yes; ghc api "repos/$REPO/issues?state=all&sort=updated&direction=desc&since=$1&per_page=100" --paginate --jq '.[] | ["item", .number, (if .pull_request then "pr" else "issue" end), .state, (.user.login // "-"), (.user.type // "User"), .created_at, ("," + ([.assignees[]?.login] | join(",")) + ","), .html_url, .title, (.body // "")] | @tsv' > "$W/lki" 2> "$W/e" || _dr=$?; DELTAREAD=''; [ "$_dr" = 0 ] || gref "what changed since $1 could not be read"
    LOOKREAD=yes; ghc api "repos/$REPO/issues/comments?since=$1&per_page=100" --paginate --jq '.[] | ["said", (.html_url | capture("/(?<n>[0-9]+)#").n), (.user.login // "-"), (.user.type // "User"), .updated_at, .html_url, (.body // "")] | @tsv' > "$W/lkc" 2> "$W/e" || _dr=$?; LOOKREAD=''; [ "$_dr" = 0 ] || gref "the comments since $1 could not be read"
    : > "$W/lkr"; awk -F'\t' '$3 == "pr" { print $2 }' "$W/lki" > "$W/lkp"; while [ -s "$W/lkp" ]; do
      head -n 25 "$W/lkp" | awk -v o="${REPO%%/*}" -v r="${REPO#*/}" 'BEGIN { A = "author { login __typename }"; printf "query { repository(owner: \"%s\", name: \"%s\") {", o, r }
        { printf " v%s: pullRequest(number: %s) { number reviews(last: 100) { nodes { %s state submittedAt updatedAt url body comments(first: 100) { nodes { %s updatedAt url body } } } } }", $1, $1, A, A } END { print " } }" }' > "$W/lk.q"
      sed -n '26,$p' "$W/lkp" > "$W/lkq"; mv "$W/lkq" "$W/lkp"
      GQREAD=yes; ghc api graphql -F query=@"$W/lk.q" --jq '.data.repository[] | select(. != null) | (.number | tostring) as $n | .reviews.nodes[] | (select((.body // "") != "") | ["said", $n, (.author.login // "-"), (.author.__typename // "User"), (.updatedAt // .submittedAt // ""), .url, ("(" + (.state | ascii_downcase | gsub("_"; " ")) + ") " + .body)]), (.comments.nodes[] | ["said", $n, (.author.login // "-"), (.author.__typename // "User"), .updatedAt, .url, (.body // "")]) | @tsv' >> "$W/lkr" 2> "$W/e" || _dr=$?; GQREAD=''; [ "$_dr" = 0 ] || gref 'the reviews could not be read'; done
    printf 'me\t%s\n' "$ME"; cat "$W/lki" "$W/lkc"; awk -F'\t' -v s="$1" '$5 >= s' "$W/lkr"; exit 0 ;;
  deploy-ask)   # v0.26.10.26.2 (R1): deploy-ask --stage <N> --commit <c> --title <t> --body-file <f>: a staging okay, D1, an issue labelled <prefix>deploy (and, while routing, its holder's label: askhold), logged `asked <n> deploy`; prints its number
    planner; S=''; C=''; TT=''; F=''; while [ $# -ge 2 ]; do case $1 in --stage) S=$2 ;; --commit) C=$2 ;; --title) TT=$2 ;; --body-file) F=$2 ;; *) usage ;; esac; shift 2; done
    [ -n "$S" ] && [ -n "$C" ] && [ -n "$TT" ] && [ -f "$F" ] || usage; ghc label create "${PFX}deploy" -R "$REPO" --force --description "$(lword deploy)" > /dev/null || gref "the label ${PFX}deploy could not be made"
    ! pron || { prfill ask "$TT" "$F"; TT=$PFT; cp "$W/pf/body" "$W/ab"; F=$W/ab; }   # BL2-3 §5: the team's form for an ask, ViD's text inside it
    askhold ''; N=$(PKIND=ask ghc issue create -R "$REPO" --title "$TT" --body-file "$F" --label "${PFX}deploy${HTK:+,${PFX}dev-$HTK}" | num_of_url) && [ -n "$N" ] || gref "the deploy okay for stage $S could not be made"; askheld "$N"; prparent ask "$N"
    twlog "asked $N deploy stage=$S commit=$C at=$(now)"; ev "ticket issue=$N stage=$S kind=deploy state=asked"; echo "$N"; exit 0 ;;
  grade-ask)   # v0.26.10.26.1 (R3): grade-ask --stage <N> --commit <c> --title <t> --body-file <f>: a stage grade's ask, S1, an issue labelled <prefix>grade (and, while routing, its holder's label: askhold), logged `asked <n> grade`; prints its number
    planner; S=''; C=''; TT=''; F=''; while [ $# -ge 2 ]; do case $1 in --stage) S=$2 ;; --commit) C=$2 ;; --title) TT=$2 ;; --body-file) F=$2 ;; *) usage ;; esac; shift 2; done
    [ -n "$S" ] && [ -n "$C" ] && [ -n "$TT" ] && [ -f "$F" ] || usage; ghc label create "${PFX}grade" -R "$REPO" --force --description "$(lword grade)" > /dev/null || gref "the label ${PFX}grade could not be made"
    ! pron || { prfill ask "$TT" "$F"; TT=$PFT; cp "$W/pf/body" "$W/ab"; F=$W/ab; }   # BL2-3 §5: the team's form for an ask, ViD's text inside it
    askhold ''; N=$(PKIND=ask ghc issue create -R "$REPO" --title "$TT" --body-file "$F" --label "${PFX}grade${HTK:+,${PFX}dev-$HTK}" | num_of_url) && [ -n "$N" ] || gref "the grade ask for stage $S could not be made"; askheld "$N"; prparent ask "$N"
    if grep -qx 'grade: ask-#' "$F"; then sed "s/^grade: ask-#\$/grade: ask-$N/" "$F" > "$W/gb"; ghc issue edit "$N" -R "$REPO" --body-file "$W/gb" > /dev/null || gref "the grade ask #$N could not be numbered"; fi   # v0.26.10.27.2: an owner's ask, numbered by its issue
    twlog "asked $N grade stage=$S commit=$C at=$(now)"; ev "ticket issue=$N stage=$S kind=grade state=asked"; echo "$N"; exit 0 ;;
  run-ask)   # v0.26.10.25.3 (R8): run-ask --step <s> --commit <c> --title <t> --body-file <f>: a close's ask, an issue labelled <prefix>run (and, while routing, its holder's label: askhold), logged `asked <n> close`; prints its number
    planner; S=''; C=''; TT=''; F=''; while [ $# -ge 2 ]; do case $1 in --step) S=$2 ;; --commit) C=$2 ;; --title) TT=$2 ;; --body-file) F=$2 ;; *) usage ;; esac; shift 2; done
    [ -n "$S" ] && [ -n "$C" ] && [ -n "$TT" ] && [ -f "$F" ] || usage; ghc label create "${PFX}run" -R "$REPO" --force --description "$(lword run)" > /dev/null || gref "the label ${PFX}run could not be made"
    ! pron || { prfill ask "$TT" "$F"; TT=$PFT; cp "$W/pf/body" "$W/ab"; F=$W/ab; }   # BL2-3 §5: the team's form for an ask, ViD's text inside it
    askhold "$S"; N=$(PKIND=ask ghc issue create -R "$REPO" --title "$TT" --body-file "$F" --label "${PFX}run${HTK:+,${PFX}dev-$HTK}" | num_of_url) && [ -n "$N" ] || gref "the close ask for $S could not be made"; askheld "$N"; prparent ask "$N"
    twlog "asked $N close step=$S commit=$C at=$(now)"; ev "ticket issue=$N step=$S kind=close state=asked"; echo "$N"; exit 0 ;;
  ask-text)   # AUTO-START R10: ask-text <n>, a close's ask as it is out: its state on the first line, then its text; ask-text <n> --body-file <f>, that text in its place
    planner; [ $# -eq 1 ] || { [ $# -eq 3 ] && [ "$2" = --body-file ] && [ -s "$3" ]; } || usage; case $1 in ''|*[!0-9]*) usage ;; esac
    [ $# -eq 1 ] || { ghc issue edit "$1" -R "$REPO" --body-file "$3" > /dev/null || gref "the text of #$1 could not be changed"; exit 0; }
    ghc issue view "$1" -R "$REPO" --json state,labels --jq '.state + "\t" + ([.labels[].name] | join(","))' > "$W/ats" && ghc issue view "$1" -R "$REPO" --json body --jq .body > "$W/atb" || gref "#$1 could not be read"; cut -f1 "$W/ats"; cat "$W/atb"; exit 0 ;;

  state-save)   # v0.26.10.25.1 (R6): ViD's records and project on vid-state/records of the state repository, as files and a bundle; nothing to push when nothing changed
    # BL-B5: in GitHub auto, ViD's console's file first (next-page.sh console); its failure stops nothing, kept in .vid/console.failed. LIVE-PANELS §4: and, the records saved, the console posted (cpost)
    GMA=''; [ "$(ghmode)" != auto ] || { GMA=1; [ ! -f "$HERE/next-page.sh" ] || sh "$HERE/next-page.sh" console > /dev/null 2>&1 || :; }
    # FP-P2 OW-5 (§4.5): a landing stopped before it ended is marked by .vid/landing/; its records and half-made commits never reach the
    # saved records, whoever saves. The save recovers nothing itself
    [ ! -d .vid/landing ] || gref 'a landing stopped before it ended (.vid/landing): run sh checks/land.sh recover first'
    tw; sturl; RP=$W/sr; git init -q "$RP"; HL=$(gn git ls-remote "$SU" refs/heads/vid-state/records refs/heads/vid-state/lock ${GMA:+refs/heads/vid-state/console} 2>/dev/null) || gref "the saved records' head and the lock could not be read (git ls-remote): nothing saved"
    T0=$(printf '%s\n' "$HL" | awk '$2 == "refs/heads/vid-state/records" { print $1 }'); LO=$(printf '%s\n' "$HL" | awk '$2 == "refs/heads/vid-state/lock" { print $1 }'); HD=$(git rev-parse HEAD) || gref 'no commit at HEAD'; rm -f "$RP/.git/hooks"/* 2>/dev/null
    # FP-P2 REC-1, for every caller: rule 1, the saved head is this folder's (.vid/state-at, the head it last restored or saved; absent,
    # none), or there is none yet; rule 2, the lock names this session (CLAUDE_CODE_SESSION_ID, else .vid/lock-session), or no one (absent,
    # or freed in place, -). The lock's commit is read only when it is not the one this folder last pushed (.vid/lock-at, `<commit> <session>`)
    # A read that fails refuses, nothing saved; one that succeeds with nothing (a repository with no branch yet) is none yet
    SA=$(cat .vid/state-at 2>/dev/null || true); [ -z "$T0" ] || [ "$T0" = "$SA" ] || gref "the saved records' head ($T0) is not the one this folder last restored or saved (${SA:-none}): another folder saved meanwhile, and nothing is saved over its records"
    if [ -n "$LO" ]; then LK=$(cat .vid/lock-at 2>/dev/null || true)
      if [ "$LO" = "${LK%% *}" ]; then LS=${LK#* }; else git init -q "$W/sl"; gn git -C "$W/sl" fetch -q "$SU" refs/heads/vid-state/lock 2>/dev/null && LS=$(git -C "$W/sl" show FETCH_HEAD:lock | sed -n 's/^session: //p') || gref 'the lock could not be read: nothing saved'; fi
      ! _mn=$(mvd "$LS") || gref "$(mvsay "$_mn") — nothing saved"; ME=${CLAUDE_CODE_SESSION_ID:-$(cat .vid/lock-session 2>/dev/null)}; [ -z "$LS" ] || [ "$LS" = - ] || [ "$LS" = "$ME" ] || gref "the lock is $LS's, not this session's: nothing saved over the records it may save"; fi
    # SPEC-ON-GITHUB R2: with a home of its own in use, the spec goes there first, and the records hold no packed copy; with none, all as before
    if homeof; then homepush; fi
    # the design's records too: .vid/design/ (the canvas line, the conversation line, the rounds, the work copy) and an open delta's folders
    for f in RUN-STATE.md budget metrics-events decide tw plans plan next tell VID-FINDINGS.md design design-delta; do [ ! -e ".vid/$f" ] || cp -R ".vid/$f" "$RP/$f"; done; nofirst "$RP" || gref 'the drafts of the Slack replies could not be read: nothing saved'; rm -rf "$RP"/decide/tmp.*; mkdir "$RP/results"; cp .vid/results/*.txt "$RP/results/" 2>/dev/null
    # EC-3.4 (ECOSYSTEM): the hub's two records, .vid/hub/seen and .vid/hub/log; never the mirror, .vid/hub.git (fetched again)
    for f in seen log; do [ ! -f ".vid/hub/$f" ] || { mkdir -p "$RP/hub" && cp ".vid/hub/$f" "$RP/hub/$f"; } || gref "the hub's $f could not be copied"; done
    # GM-4 F3 (I2), GM-2 T12: in GitHub manual alone, the one read and the read before it, alone of .vid/round/, for the call page's
    # what is new after a restore; GM-4 §1: in GitHub auto, whose round read changes every tick and has no page that reads the one
    # before, nothing of .vid/round/ is saved, as before. Copied into the save's scratch folder by its own name ($W/sr, RP), so the copy
    # reads as one into scratch, never a record copied back over (M10 rule 1)
    if manual; then for f in read read.prev; do [ ! -f ".vid/round/$f" ] || { mkdir -p "$W/sr/round" && cp ".vid/round/$f" "$W/sr/round/$f"; } || gref "the round's $f could not be copied"; done; fi
    # GM-3 S2 (GM M15): the bundle carries refs/vid/*, the take-over commits among them; it is reused only when HEAD and they are unchanged
    HK=$(printf '%s\n' "$HD"; git for-each-ref --format='%(objectname) %(refname)' refs/vid/) || gref 'the refs under refs/vid could not be read'
    # call-cost part 4 (K21, C5): the saved head this folder last saved or restored is kept as a local ref (vrec), so the save reads it with
    # no fetch: 2 GitHub calls, the read above and the push; a fetch, the third, only when it is not kept
    VR=$(vrec) || gref 'the saved records could not be kept locally (vid-records.git)'; echo "$VR/objects" > "$RP/.git/objects/info/alternates" || gref 'the saved records could not be read locally'
    if [ -n "$T0" ] && ! git --git-dir="$VR" cat-file -e "$T0^{commit}" 2>/dev/null; then gn git --git-dir="$VR" fetch -q "$SU" "+refs/heads/vid-state/records:refs/heads/records" || gref "$ST could not be fetched"
      git --git-dir="$VR" cat-file -e "$T0^{commit}" 2>/dev/null || gref "$ST could not be fetched"; fi; printf '%s\n' "$HK" > "$RP/home.head"
    if [ -n "$HM" ]; then :; elif [ -n "$T0" ] && [ "$(git -C "$RP" show "$T0:home.head" 2>/dev/null)" = "$HK" ]; then git -C "$RP" show "$T0:home.bundle" > "$RP/home.bundle"; else git bundle create -q "$RP/home.bundle" --all 2>/dev/null || gref 'the project could not be bundled'; fi
    # FIX-BATCH-T2 (B-13): the add with core.longpaths, and checked, so a refused add never drops records without a word
    git -C "$RP" -c core.longpaths=true -c core.excludesFile=/dev/null add -A -f . || gref 'the records could not be staged (above): nothing saved'; TR=$(git -C "$RP" write-tree); if [ -n "$T0" ] && [ "$(git -C "$RP" rev-parse "$T0^{tree}")" = "$TR" ]; then git --git-dir="$VR" update-ref refs/heads/records "$T0" 2>/dev/null || :; echo "$T0" > "$W/sa" || exit 1; put .vid/state-at < "$W/sa" || exit 1; echo 'ViD github: the records are as saved'; [ -z "$HKL" ] || echo "$HKL"; cpost; exit 0; fi
    set -- -m 'ViD records'; [ -z "$T0" ] || set -- -p "$T0" "$@"; C=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid git -C "$RP" commit-tree "$TR" "$@") || gref 'the records could not be committed'
    gct 'git push'; git -C "$RP" push -q "$SU" "$C:refs/heads/vid-state/records" 2> "$W/e" || { : > "$W/netfail"; sed 's/^/    /' "$W/e" >&2; gref "the records could not be pushed to $ST"; }; vrput "$RP" "$C"; echo "$C" > "$W/sa" || exit 1; put .vid/state-at < "$W/sa" || exit 1; echo "ViD github: the records saved to $ST"; [ -z "$HKL" ] || echo "$HKL"; cpost; exit 0 ;;

  state-restore)   # v0.26.10.25.1 (R6): state-restore <repo> in an empty folder, or with no repository in a project whose records are behind the branch
    # FP-P2 REC-2, OW-5: refused while .vid/landing/ marks a landing stopped before it ended, so a recovery never puts its backups over
    # records restored after it
    [ ! -d .vid/landing ] || gref 'a landing stopped before it ended (.vid/landing): run sh checks/land.sh recover first'
    EX=''; [ ! -e .git ] || EX=1
    # call-cost part 4: the state repository's heads read once (ls-remote --heads, as one call as the records' head alone) and kept in the
    # call's folder for the lock's take that follows (heads: its address, then the lines)
    if [ -n "${1:-}" ]; then auth; stpriv "$1"; else tw; sturl; fi; gn git ls-remote --heads "$SU" > "$W/lsh" 2> "$W/lse" || { awk '!s[$0]++ { print "    " $0 }' "$W/lse" >&2; gref "the saved records' head could not be read from $ST: nothing restored"; }
    [ -z "$VCF" ] || { printf '%s\n' "$SU"; cat "$W/lsh"; } > "$VCF/heads" 2>/dev/null || :
    # RECORDS-REPO §3.1, §3.3: norec, no records there: named by the caller, a refusal that says where they moved, when its lock does; else none yet.
    # A records branch left with no files (the old place's, where it is the default branch) holds none
    A1=${1:-}; norec() { if [ -n "$A1" ]; then _mn=$(mvat "$SU" "$W/lsh") || _mn=''; gref "$ST holds no records${_mn:+: the records moved to $_mn: run /vid:vid-run $_mn in an empty folder}"; fi; echo 'ViD github: no records saved yet'; exit 0; }
    T0=$(awk '$2 == "refs/heads/vid-state/records" { print $1; exit }' "$W/lsh"); [ -n "$T0" ] || norec   # BL-B2 R4: a failed read is an error, not no records; its error lines shown each once (gn's retry writes them twice)
    [ "$T0" != "$(cat .vid/state-at 2>/dev/null)" ] || { echo 'ViD github: the records are current'; exit 0; }; RP=$W/sr; mkdir "$W/rt"; git init -q "$RP"; gn git -C "$RP" fetch -q "$SU" refs/heads/vid-state/records && RA=$(git -C "$RP" rev-parse FETCH_HEAD) && git -C "$RP" archive FETCH_HEAD | tar -x -C "$W/rt" || gref "$ST could not be read"
    [ "$(git -C "$RP" rev-parse "$RA^{tree}")" != "$(git -C "$RP" hash-object -t tree /dev/null)" ] || norec
    if homeof "$W/rt/tw"; then hrest   # SPEC-ON-GITHUB R3
    else if [ -e .git ]; then gn git fetch -q "$W/rt/home.bundle" HEAD && git -c core.longpaths=true merge -q --ff-only FETCH_HEAD || gref 'the project is not behind the saved one'; else [ -z "$(ls -A)" ] || gref 'state-restore <repo> takes an empty folder'; git clone -q -c core.longpaths=true "$W/rt/home.bundle" . && git remote remove origin || gref 'the project could not be cloned from its bundle'; fi
    gn git fetch -q "$W/rt/home.bundle" '+refs/vid/*:refs/vid/*' || gref 'the refs under refs/vid could not be restored from the bundle'; fi   # GM-3 S2 (GM M15)
    # FB-1 A1: the commit checks are not switched on here: the connect's hooks step, after the restore in every start, does it once they pass
    # FP-P2 REC-2: into an existing project, the records about to be replaced (the files the save carries) are first kept in
    # .vid/replaced/<time>, the newest five kept; a copy that cannot be made stops the restore, nothing replaced
    if [ -n "$EX" ]; then KT=$(date -u '+%Y-%m-%dT%H-%M-%SZ'); KP=.vid/replaced/$KT; _k=1; mkdir -p .vid/replaced || gref '.vid/replaced could not be made: nothing restored'
      until mkdir "$KP" 2>/dev/null; do _k=$((_k + 1)); [ "$_k" -lt 50 ] || gref "no folder could be made under .vid/replaced: nothing restored"; KP=.vid/replaced/$KT-$_k; done
      ( for f in RUN-STATE.md budget metrics-events decide tw plans plan next tell VID-FINDINGS.md design design-delta; do [ ! -e ".vid/$f" ] || cp -R ".vid/$f" "$KP/$f" || exit 1; done; rm -rf "$KP"/decide/tmp.*
        if ls .vid/results/*.txt > /dev/null 2>&1; then mkdir "$KP/results" && cp .vid/results/*.txt "$KP/results/" || exit 1; fi
        for f in hub/seen hub/log round/read round/read.prev; do [ ! -f ".vid/$f" ] || { mkdir -p "$KP/${f%/*}" && cp ".vid/$f" "$KP/$f"; } || exit 1; done ) || { rm -rf "$KP"; gref "this folder's records could not be kept in $KP: nothing restored"; }
      ls .vid/replaced | sort -r | awk 'NR > 5' | while read -r _o; do rm -rf ".vid/replaced/$_o"; done
      # said as the restore's last line, whether it ends restored or refused, so the connect's records line names it
      KL="ViD github: this folder's records before the restore are kept in $KP (records not saved from here are there)${HKN:+; commits the saved records do not name are kept here on the branch $HKN}"; trap 'echo "$KL"; rm -rf "$W"' EXIT; fi
    mkdir -p .vid; for f in RUN-STATE.md budget metrics-events decide tw plans plan next tell results VID-FINDINGS.md design design-delta; do if [ ! -e "$W/rt/$f" ]; then rm -rf ".vid/$f"; elif [ -d "$W/rt/$f" ]; then putd ".vid/$f" "$W/rt/$f" || exit 1; else put ".vid/$f" < "$W/rt/$f" || exit 1; fi; done
    # EC-3.4 (ECOSYSTEM): the hub's two records as saved, one the save lacks removed; the mirror is not restored (the next read fetches it)
    for f in seen log; do if [ -f "$W/rt/hub/$f" ]; then { mkdir -p .vid/hub && put ".vid/hub/$f" < "$W/rt/hub/$f"; } || exit 1; else rm -f ".vid/hub/$f"; fi; done
    # GM-4 F3 (I2), GM-2 T12: in GitHub manual alone, the one read and the read before it, as one pair: a save that holds round/ gives
    # both back (one it lacks removed); a save with no round/ leaves .vid/round/ as it is, and nothing else of .vid/round/ is ever
    # touched. GM-4 §1: in GitHub auto the restore leaves .vid/round/ as before
    if manual && [ -d "$W/rt/round" ]; then mkdir -p .vid/round; for f in read read.prev; do if [ -f "$W/rt/round/$f" ]; then put ".vid/round/$f" < "$W/rt/round/$f" || exit 1; else rm -f ".vid/round/$f"; fi; done; fi
    # FP-P2 REC-2: state-at, the commit fetched and put in, written as soon as the records are in, before the spec and results fetches
    echo "$RA" > "$W/sa" || exit 1; put .vid/state-at < "$W/sa" || exit 1; { VR=$(vrec) && vrput "$RP" "$RA"; } || :   # call-cost part 4 (K21): kept locally
    [ -z "$HM" ] || hrat; tw; specgit; sh "$HERE/github.sh" results-fetch > /dev/null || gref 'the code repository could not be fetched'; echo "ViD github: the records restored from $ST"; exit 0 ;;

  copy)   # RECORDS-REPO R3 (§4): an early private copy of the project on GitHub, before its records have a place; no ticket mode, no settings
    # and no .vid/tw/ needed or made. The answer is this repository's git configuration, vid.copy: the copy's <owner>/<name>, or no; its address
    # the remote vid-copy, with no fetch line, so no remote branch is kept. asked: `yes <name>`, `no` or `unasked`. set: the repository made private, or used
    # under oth's rule, kept, and pushed. push: HEAD to its main, never forced, the repository read as private first; nothing with no copy, or once
    # the records are saved (.vid/state-at). A push that fails is one line and exit 0: it stops nothing. held (SPEC-ON-GITHUB R4): `held <login> <UTC
    # time>` when the spec's home in use, or the copy, says someone else is in charge of the spec since this folder; nothing when not, with no copy,
    # or once the records are saved; one fetch, exit 1 when GitHub could not be read. push runs it first: held or unread, nothing is sent
    CA=${1:-}; [ $# -eq 0 ] || shift; CN=$(git config --get vid.copy 2>/dev/null || true)
    git rev-parse -q --verify HEAD > /dev/null 2>&1 || [ "$CA" = asked ] || gref 'no commit here yet: there is nothing to copy'
    # chold: HL `<login> <since>` when held; exit 1 unread, GitHub's words in $W/hfe. HU as this repository keeps the copy's address, else read
    chold() { HL=''; case $CN in */*) ;; *) return 0 ;; esac; [ ! -f .vid/state-at ] || return 0; HU=$(git config --get remote.vid-copy.url 2>/dev/null || true)
      if homeof && [ "$(lc "$HM")" != "$(lc "$CN")" ]; then auth; HU=$(rurl "$HM" 2> "$W/hfe") || return 1; fi; [ -n "$HU" ] || { echo 'no address is kept' > "$W/hfe"; return 1; }
      hscr; hfetch || return 1; git --git-dir="$HR" show refs/home/vid/in-charge:in-charge > "$W/hc" 2>/dev/null || return 0; hsaid "$W/hc"; [ -n "$HCL" ] || return 0
      [ "$(hkey "$W/hc" | tail -n 1)" = "$(hkey .vid/tw/in-charge | tail -n 1)" ] || HL="$HCL $HCD"; }
    cpush() { [ ! -f .vid/state-at ] || return 0; nosent() { echo "ViD: the copy on GitHub was not brought up to date ($(ghwhy "$1")); your work here is safe, and the next approval tries again"; }
      _cp=$(ghc repo view "$CN" --json isPrivate,url --jq '"\(.isPrivate)\t\(.url)"' 2> "$W/ce") && [ -n "$_cp" ] || { [ -s "$W/ce" ] || echo 'no answer' > "$W/ce"; nosent "$W/ce"; return 0; }
      [ "${_cp%%"$(printf '\t')"*}" = true ] || { echo "ViD: $CN is public now: nothing was sent"; return 0; }   # its address from the same answer, never one kept before
      chold || { nosent "$W/hfe"; return 0; }; if [ -n "$HL" ]; then echo "ViD: the spec is planned from another folder since ${HCD%%T*}, $HCL in charge. Nothing is approved here any more: make this change in an empty folder, with /vid:vid-fix $CN, and $HCL is asked for the yes"
        _cb=$(hfnd main); git --git-dir="$HR" log --format='%h %s' "$(git rev-parse HEAD)" ${_cb:+"^$_cb"} > "$W/cun"; [ ! -s "$W/cun" ] || echo "ViD: approved here and not sent, so not in the spec: $(head -n 10 "$W/cun" | paste -sd ';' - | sed 's/;/; /g')$(awk 'END { if (NR > 10) print "; and " NR - 10 " more" }' "$W/cun"). $HCL can make them a change"; return 0; fi
      if git push -q "${_cp#*"$(printf '\t')"}" HEAD:refs/heads/main 2> "$W/ce"; then echo "ViD: the copy on GitHub, $CN, is up to date"
        HM=$CN; ! hatof || { awk -v h="$(git rev-parse HEAD)" '$1 == "at" && $3 == "main" { $2 = h } { print }' .vid/home-at > "$W/hap" && put .vid/home-at < "$W/hap"; }; else nosent "$W/ce"; fi; }
    case $CA in
      asked) [ $# -eq 0 ] || usage; case $CN in '') echo unasked ;; no) echo no ;; *) echo "yes $CN" ;; esac ;;
      no) [ $# -eq 0 ] || usage; git config vid.copy no || gref 'the answer could not be kept'; echo 'ViD: no copy on GitHub; not asked again' ;;
      push) [ $# -eq 0 ] || usage; case $CN in */*) cpush ;; esac ;;
      held) [ $# -eq 0 ] || usage; chold || { echo "ViD: whether someone else is in charge of the spec could not be read: $(ghwhy "$W/hfe")" >&2; exit 1; }; [ -z "$HL" ] || echo "held $HL" ;;
      set) NC=${1:-}; [ "${2:-}" = --words ] && [ $# -eq 3 ] && [ -n "$(printf %s "$3" | tr -d '[:space:]')" ] || usage
        printf %s "$NC" | grep -Eq '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$' || gref "$NC is not <owner>/<name>"
        auth; rc=0; mkrepo copy "$NC" || rc=$?; [ "$rc" != 2 ] || gref "$NC exists and is not private: the copy goes only to a private repository; make it private, or name another"
        [ "$rc" = 0 ] || gref "the repository $NC could not be made"; _cu=$(ghc repo view "$NC" --json url --jq .url) && [ -n "$_cu" ] && git config remote.vid-copy.url "$_cu" && git config vid.copy "$NC" || gref "the address of $NC could not be kept"
        _cl=$(ghme); [ -z "$_cl" ] || git config vid.login "$_cl" || :   # SPEC-ON-GITHUB R7: whose yes the commits' Said-by: names
        CN=$NC; echo "ViD: $NC $(if [ "$MKD" = created ]; then echo 'made, private'; else echo 'used, private'; fi)"; cpush ;;
      *) usage ;; esac; exit 0 ;;

  in-charge)   # SPEC-ON-GITHUB R6, R7: who is in charge, against the sign-in's own login (ghme; no call where the call's folder holds the
    # sign-in): `me <login>`, `other <login> <since>`, `none` (no line yet) or `unread` (exit 1, GitHub's words on standard error). Each read
    # keeps the login as this repository's vid.login, whose name the commit-msg hook writes under a yes. It asks nothing of ticket mode or a
    # setting, as home-open runs it. --take "<words>": the login's own line written, on top of an open claim's (none when it is in charge
    # already and no claim is open); --first: the same with no words, only where no line stands. --settle, a start's: an open claim
    # (.vid/home-claim) first: one naming this project's own state repository is taken into the record; another's is `runs <login> <since>
    # <its state repository>`, exit 1; one naming none is `other`, whoever's it is, until --take
    IO=''; IW=''; case ${1:-} in '') [ $# -eq 0 ] || usage ;; --first|--settle) [ $# -eq 1 ] || usage; IO=$1 ;;
      --take) [ $# -eq 2 ] || usage; IO=$1; IW=$(icwords "$2"); [ -n "$(printf %s "$IW" | tr -d ' ')" ] || usage ;; *) usage ;; esac
    IM=$(auth; ghme) || { echo unread; exit 1; }; vlkeep "$IM" || { { cat "$W/auth" 2>/dev/null || cat "$VCF/auth" 2>/dev/null; } | sed 's/^/    /' >&2; echo unread; gref 'GitHub did not say which login is signed in (its words above)'; }
    IC=''
    if [ -n "$IO" ] && icopen; then IR=$(sed -n 's/^state-repo:[[:space:]]*//p' .vid/home-claim | head -n 1 | sed 's/[[:space:]]*$//'); IL=$(iclast .vid/home-claim); _is=$(skey state-repo); [ -n "$_is" ] || _is=$(skey spec-repo)   # a project from before keeps its records there
      if [ -n "$IR" ] && [ "$(lc "$IR")" != "$(lc "$_is")" ]; then echo "runs $IL $IR"; gref "${IL% *} runs the delivery since ${IL#* }, with its records in $IR"
      elif [ -n "$IR" ]; then sed 's/$/ words="-"/' "$W/icn" | icput || exit 1
      elif [ "$IO" = --take ]; then sed 's/$/ words="-"/' "$W/icn" | icput || exit 1; IC=1
      elif [ "$IO" = --settle ]; then echo "other $IL"; exit 0
      else gref "${IL% *} opened the spec since ${IL#* }"; fi; fi
    IL=$(iclast "$ICF"); [ -n "$IL" ] && [ "$(lc "${IL% *}")" = "$(lc "$IM")" ] && IS=1 || IS=''
    case $IO in --take) [ -n "$IS" ] && [ -z "$IC" ] || { printf 'in-charge %s since=%s by=%s words="%s"\n' "$IM" "$(now)" "$IM" "$IW" | icput || exit 1; IS=1; } ;;
      --first) [ -n "$IL" ] || { printf 'in-charge %s since=%s by=%s words="-"\n' "$IM" "$(now)" "$IM" | icput || exit 1; IS=1; } ;; esac
    if [ -n "$IS" ]; then echo "me $IM"; elif [ -n "$IL" ]; then echo "other $IL"; else echo none; fi; exit 0 ;;

  hand-over)   # SPEC-ON-GITHUB R6: hand-over <login> --words "<the words of the one in charge>", both modes: that login is in charge from now. With
    # no words: what the login will be able to read, printed, and refused, so the person is told it before their yes. Refused: no home in use,
    # a name that is no GitHub login, someone not in charge. The lock borrowed when this session holds it (left held, for the call's end),
    # else taken, the folder brought to the saved records, and freed. The line counts once it is saved: a save refused takes it back
    tw; stloc; WHO=${1:-}; [ -n "$WHO" ] || usage; shift; HW=''; case $# in 0) ;; 2) [ "$1" = --words ] || usage; HW=$(icwords "$2") ;; *) usage ;; esac
    HM=$(twkey spec-home); awk -v n="$(lc "$HM")" 'n != "" && $1 == "spec-home" && tolower($2) == n { f = 1 } END { exit !f }' .vid/tw/log 2>/dev/null || gref "the spec has no home of its own on GitHub yet, so nobody is recorded in charge of it: name one (sh checks/planner.sh setup spec-home <owner/name> --words \"<their words>\"), and the next start makes it"
    lform "$(printf %s "$WHO" | tr _ -)" || gref "'$WHO' is not a GitHub login"   # an organisation's managed accounts hold one _
    FR=''; hno() { [ -z "$FR" ] || sh "$HERE/github.sh" lock-free > /dev/null 2>&1 || :; gref "$*"; }
    icme() { _hi=$(sh "$HERE/github.sh" in-charge) || hno 'who is signed in to GitHub could not be read: nothing handed over'; case $_hi in 'me '*) HI=${_hi#me } ;;
        'other '*) _hi=${_hi#other }; hno "${_hi% *} is in charge since ${_hi#* }: only they hand it over" ;; *) hno 'nobody is recorded in charge yet: the next start records it' ;; esac; }
    icme; [ "$(lc "$WHO")" != "$(lc "$HI")" ] || gref "$WHO is in charge already, in any folder where they are signed in: /vid:vid-run $ST in an empty folder goes on there$(! manual || echo " (then /vid:vid-next, in GitHub manual)"), once no run holds the delivery, and asks nothing about taking it over"
    USERREAD=yes; HT=$(ghc api "users/$WHO" --jq .type 2> "$W/e") || gref "$WHO could not be read as a GitHub login: $(ghwhy "$W/e")"; USERREAD=''; [ "$HT" = User ] || gref "$WHO is not a person's login on GitHub ($HT)"
    if [ -z "$(printf %s "$HW" | tr -d ' ')" ]; then HS=''; xlocal || [ -z "$SPEC" ] || [ "$(lc "$SPEC")" = "$(lc "$ST")" ] || HS=" $SPEC,"
      echo "$WHO will be able to read everything in $ST, from its first day: your words, the plan, drafts of chat messages, notes on people. You give them write access on GitHub to: $REPO,$HS $HM, $ST. ViD adds nobody."
      gref 'nothing handed over yet: it needs the yes, in words, of the one in charge, given after they were told the line above (--words "<their words>")'; fi
    HL=${CLAUDE_CODE_SESSION_ID:-$(cat .vid/lock-session 2>/dev/null || true)}
    [ -n "$HL" ] && sh "$HERE/github.sh" lock-renew > /dev/null 2>&1 || { sh "$HERE/github.sh" lock-take "${HL:-hand-over-$$-$(date +%s)}" > "$W/ho" 2>&1 || gref "$(tail -n 1 "$W/ho" | sed 's/^ViD github: refused — //')"; FR=1
      sh "$HERE/github.sh" state-restore > "$W/ho" 2>&1 || hno "$(tail -n 1 "$W/ho" | sed 's/^ViD github: refused — //')"; icme; }
    cp "$ICF" "$W/ic0" && printf 'in-charge %s since=%s by=%s words="%s"\n' "$WHO" "$(now)" "$HI" "$HW" | icput || hno "$ICF could not be written"
    sh "$HERE/github.sh" state-save > "$W/ho" 2>&1 || { put "$ICF" < "$W/ic0" || :; sed '$d' "$W/ho" >&2; hno "$WHO is not in charge yet, as it could not be saved: $(tail -n 1 "$W/ho" | sed 's/^ViD github: refused — //')"; }
    [ -z "$FR" ] || sh "$HERE/github.sh" lock-free > "$W/ho" 2>&1 || echo "ViD github: the lock could not be freed: $(tail -n 1 "$W/ho")" >&2
    echo "ViD github: $WHO is in charge from now"; echo "They type, in an empty folder: /vid:vid-run $ST"; ! manual || echo 'Then, in that folder: /vid:vid-next'; exit 0 ;;

  home-setup)   # SPEC-ON-GITHUB R1: the spec's home, spec-home:, made private when missing, or used: private, and holding nothing of others (oth). One
    # that says who is in charge is judged first (hclaim): not this delivery's, the file kept in .vid/home-claim, refused. Its first branch is main;
    # then vid/in-charge is pushed over what was read there. Its line in .vid/tw/log, written last, puts the home in use
    tw; HM=$(twkey spec-home); [ -n "$HM" ] || gref ".vid/tw/settings names no spec-home: <owner>/<name>"
    printf %s "$HM" | grep -Eq '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$' || gref "spec-home: '$HM' is not <owner>/<name>"
    for k in repo spec-repo state-repo; do [ "$(lc "$(twkey "$k")")" != "$(lc "$HM")" ] || gref "spec-home: $HM is the $k:; the spec's home is a repository of its own"; done
    git rev-parse -q --verify HEAD > /dev/null 2>&1 || gref 'no commit here yet: there is no spec to put in a home'
    HU=''; : > "$W/hfound"; HC=''; OTHR=home; if hread "$HM"; then [ "$HPR" = true ] || gref "$HM exists and is not private: the spec goes only to a private repository; make it private, or name another"
      hscr; hfetch || gref "the branches of $HM could not be read: $(ghwhy "$W/hfe")"; hclaim || gref "$HM: $HCW"; [ -z "$HC" ] || [ -z "$HCR" ] || OTHR=no; fi   # its file names this project's own state repository: this delivery's, whatever its main holds
    rc=0; mkrepo spec-home "$HM" || rc=$?; [ "$rc" != 2 ] || gref "$HM exists and is not private: the spec goes only to a private repository; make it private, or name another"
    [ "$rc" = 0 ] || gref "the spec's home $HM could not be made"; [ -n "$HU" ] || hread "$HM" || gref "no access to $HM"; [ "$HPR" = true ] || gref "$HM is not private"
    [ -n "$(hkey .vid/tw/in-charge)" ] || sh "$0" in-charge --first > "$W/ic" 2>&1 || gref "who is in charge could not be recorded: $(tail -n 1 "$W/ic" | sed 's/^ViD github: refused — //')"
    hscr; [ "$MKD" = created ] || hfetch || gref "the branches of $HM could not be read: $(ghwhy "$W/hfe")"; [ ! -s "$W/hfound" ] || hclaim || gref "$HM: $HCW"; : > "$W/hats"; HD=$(git rev-parse HEAD)
    if [ ! -s "$W/hfound" ]; then echo "$HD main" > "$W/hwant"; hpush "$W/hwant" "$W/hfound" || gref "the spec could not be pushed to $HM: $(ghwhy "$W/hpe")"; echo "$HD main" > "$W/hats"
    else _hf=$(hfnd main); [ -z "$_hf" ] || ! { hanc "$_hf" "$HD" || hempty "$_hf"; } || echo "$_hf main" > "$W/hats"; fi
    hmine; echo "$HI vid/in-charge" > "$W/hwant"; hpush "$W/hwant" "$W/hfound" || gref "who is in charge could not be put on $HM: $(ghwhy "$W/hpe")"; cat "$W/hwant" >> "$W/hats"
    hatput - - "$(hwho | hsum)" "$W/hats"; if [ "$MKD" = created ]; then MKD=made; else MKD=exists; fi; twlog "spec-home $HM $MKD at=$(now)"
    if [ "$MKD" = made ]; then echo "ViD github: the spec's home $HM made, private"; else echo "ViD github: the spec's home $HM exists (private)"; fi; exit 0 ;;

  home-save)   # SPEC-ON-GITHUB R5: before the dev side is told of a commit: nothing with no home in use, or when the home holds HEAD and refs/vid/* and the
    # records' last save named them; else the save, its refusal this one's, the reason last
    homeof || exit 0; hk > "$W/hk" 2>/dev/null || gref 'no commit at HEAD'
    if [ "$(hat refs)" = "$(hsum < "$W/hk")" ] && _hv=$(vrec) && _hs=$(cat .vid/state-at 2>/dev/null) && git --git-dir="$_hv" show "$_hs:home.head" 2>/dev/null | cmp -s - "$W/hk"; then exit 0; fi
    sh "$0" state-save 2>&1; exit $? ;;

  home-place)   # SPEC-ON-GITHUB R8: a project with no spec-home:, one line for each start; no call to GitHub
    [ -z "$(twkey spec-home)" ] || exit 0; SPEC=$(twkey spec-repo); stloc; EX=$(git config --get vid.copy 2>/dev/null || true); case $EX in */*) ;; *) EX='' ;; esac
    for k in repo spec-repo state-repo; do [ "$(lc "$EX")" != "$(lc "$(twkey "$k")")" ] || EX=''; done; [ -n "$EX" ] || EX=$(twkey repo)-vid-home
    echo "the spec is kept with ViD's private records in $ST, where whoever writes the spec would read those too. To give it a home of its own, name a private repository (for example $EX)."; exit 0 ;;

  home-open)   # SPEC-ON-GITHUB R4: home-open <owner/name> --words "<w>" [--take-over "<w>"], in an empty folder: the project from the spec's home, with no
    # remote kept, and the login that opens it in charge, pushed last over exactly what was read there, so of two one is refused. Exit 3: another opened it
    # and no delivery runs, so a take-over is asked, the question the last line. A refusal leaves the folder empty
    HM=${1:-}; HW=''; HT=''; [ $# -eq 0 ] || shift; while [ $# -gt 0 ]; do [ $# -ge 2 ] || usage; case $1 in --words) HW=$2 ;; --take-over) HT=$2; [ -n "$(printf %s "$HT" | tr -d '[:space:]')" ] || usage ;; *) usage ;; esac; shift 2; done
    [ -n "$(printf %s "$HW" | tr -d '[:space:]')" ] || usage; printf %s "$HM" | grep -Eq '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$' || gref "$HM is not <owner>/<name>"
    [ -z "$(ls -A)" ] || gref 'home-open takes an empty folder'; chsign; auth; ME=$(ghme); [ -n "$ME" ] || gref 'GitHub did not say which login is signed in'
    hread "$HM" || gref "$HM could not be read: $(ghwhy "$W/hve")"; [ "$HPR" = true ] || gref "$HM is not a private repository: the spec's home is private"
    HR=$W/hr; git init -q --bare "$HR"; hfetch || { chpw "$W/hfe"; gref "$HM could not be read: $(ghwhy "$W/hfe")"; }
    ! grep -q ' vid-state/' "$W/hfound" || gref "ViD's records are there: /vid:vid-run $HM goes on with that delivery"
    _hf=$(hfnd main); [ -n "$_hf" ] && git --git-dir="$HR" cat-file -e "$_hf:PRD.md" 2>/dev/null || gref "$HM holds no spec: its main has no PRD.md"
    if git --git-dir="$HR" show refs/home/vid/in-charge:in-charge > "$W/hc" 2>/dev/null; then hsaid "$W/hc"; [ -z "$HCR" ] || gref "$HCW"; [ -n "$HT" ] || { echo "$HCW"; exit 3; }; else : > "$W/hc"; HT=''; fi
    [ -z "$(ls -A)" ] || gref 'home-open takes an empty folder'
    trap 'find . -mindepth 1 -maxdepth 1 -exec rm -rf {} +; rm -rf "$W"' EXIT; sigend   # from here to its last line the folder's content is this call's
    git init -q . && git config core.longpaths true && gn git fetch -q --no-tags "$HR" refs/home/main 2> "$W/hge" && git -c core.longpaths=true checkout -q -B main "$_hf" 2>> "$W/hge" || gref "the project could not be laid out: $(ghwhy "$W/hge")"
    git config vid.copy "$HM" && git config remote.vid-copy.url "$HU" && git config vid.login "$ME" || gref 'the home could not be kept in this repository'
    mkdir -p .vid/tw; [ ! -s "$W/hc" ] || put .vid/home-claim < "$W/hc" || gref '.vid/home-claim could not be written'; sh "$0" in-charge --take "${HT:-$HW}" > "$W/ic" 2>&1 || gref "who is in charge could not be recorded: $(tail -n 1 "$W/ic" | sed 's/^ViD github: refused — //')"
    hmine; echo "$HI vid/in-charge" > "$W/hwant"; hpush "$W/hwant" "$W/hfound" || gref "$HM was not opened: $(ghwhy "$W/hpe"): if someone else opened it meanwhile, open it again to see who"
    trap 'rm -rf "$W"' EXIT; trap - INT TERM; rm -f .vid/home-claim; echo "$_hf main" >> "$W/hwant"; hatput "$_hf" "$(hk | hsum)" "$(hwho | hsum)" "$W/hwant"; twlog "spec-home $HM exists at=$(now)"
    [ ! -d checks/hooks ] || sh "$HERE/connect.sh" hooks   # FB-1 A1: the commit checks, on once they pass on what was opened, before anybody commits
    echo "ViD github: the spec opened from $HM; in charge: $ME"; exit 0 ;;

  change-open)   # SPEC-ON-GITHUB part 2, R9: change-open <home>, in an empty folder: a spec folder, where a change is prepared and handed in: the home's main,
    # in GitHub manual's form, with nothing of the lock, the records or who is in charge. A refusal leaves the folder empty; nothing on GitHub changes
    [ $# -eq 1 ] || usage; HM=$1; printf %s "$HM" | grep -Eq '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$' || gref "$HM is not <owner>/<name>"; [ -z "$(ls -A)" ] || gref 'change-open takes an empty folder'
    chsign; SPC=$HM; auth; ME=$(ghme); [ -n "$ME" ] || gref 'GitHub did not say which login is signed in'; hread "$HM" || gref "$HM could not be read: $(ghwhy "$W/hve")"; [ "$HPR" = true ] || gref "$HM is not a private repository: the spec's home is private"
    HR=$W/hr; git init -q --bare "$HR"; gn git --git-dir="$HR" fetch -q --no-tags "$HU" '+refs/heads/main:refs/home/main' '+refs/heads/vid/in-charge*:refs/home/vid/in-charge*' 2> "$W/hfe" ||
      { chpw "$W/hfe"; _hf=$(gn git ls-remote "$HU" refs/heads/main 2> /dev/null) && [ -z "$_hf" ]; } || gref "$HM could not be read: $(ghwhy "$W/hfe")"   # a home with no main yet was read
    _hf=$(git --git-dir="$HR" rev-parse -q --verify refs/home/main); [ -n "$_hf" ] && git --git-dir="$HR" cat-file -e "$_hf:PRD.md" 2>/dev/null || gref "$HM holds no spec: its main has no PRD.md"
    git --git-dir="$HR" show refs/home/vid/in-charge:in-charge > "$W/hc" 2>/dev/null || : > "$W/hc"; git --git-dir="$HR" show "$_hf:PRD.md" > "$W/hp"; chs2 "$W/hc" "$W/hp"; [ -z "$(ls -A)" ] || gref 'change-open takes an empty folder'
    trap 'find . -mindepth 1 -maxdepth 1 -exec rm -rf {} +; rm -rf "$W"' EXIT; sigend   # from here to its last line the folder's content is this call's
    git init -q . && git config core.longpaths true && gn git fetch -q --no-tags "$HR" refs/home/main 2> "$W/hge" && git -c core.longpaths=true checkout -q -B main "$_hf" 2>> "$W/hge" || gref "the spec could not be laid out: $(ghwhy "$W/hge")"
    git config vid.login "$ME" && mkdir -p .vid/plan && printf 'mode: tickets\n' > .vid/RUN-STATE.md && printf 'setup-answered key=github-mode value="manual" words="a spec folder" at=%s\n' "$(now)" > .vid/plan/setup || gref 'the folder'"'"'s records could not be written'; chput
    trap 'rm -rf "$W"' EXIT; trap - INT TERM; echo "ViD github: a spec folder of $HM at $(printf %.12s "$_hf"); in charge: $HCL"; exit 0 ;;

  change-who)   # R9: in a spec folder, the home read again: its main fetched as refs/spec-home/main, S-2's number and closed stages kept, or refused when the
    # two sides' numbers are too far apart. Prints `in-charge <login>`, `spec-contract <n>` and `main <commit>`
    [ -f .vid/spec-folder ] || gref 'this is no spec folder'; chome; chaddr; ME=$(ghme); [ -n "$ME" ] || gref 'GitHub did not say which login is signed in'; gn git -c core.hooksPath=/dev/null fetch -q --no-tags "$HU" '+refs/heads/main:refs/spec-home/main' '+refs/heads/vid/in-charge:refs/spec-home/in-charge' 2> "$W/hfe" || gref "$HM could not be read: $(ghwhy "$W/hfe")"
    git show refs/spec-home/in-charge:in-charge > "$W/hc" 2>/dev/null || : > "$W/hc"; git show refs/spec-home/main:PRD.md > "$W/hp" 2>/dev/null || : > "$W/hp"; chs2 "$W/hc" "$W/hp"; chput; echo "in-charge $HCL"; echo "spec-contract $SN"; echo "main $(git rev-parse refs/spec-home/main)"; exit 0 ;;

  change-list)   # R12: change-list [<n>…]: the home's changes, its oldest 30 open pull requests, the 20 closed or merged last and each one named, by one
    # read. Tab-separated: `main <commit>`; `more <how many are open>`, past 30; `change <n> <login> <head> <open|closed|merged> <branch>`; `edited <n> <time>`, its text's last edit; `body <n>
    # <line>`; `say <n> <login> <edited|as-written> <time> <text>`, its lines joined by \001; `other <n> <login> <title>`, an open one that is no change
    # and the planner's requests, S-12, of the oldest 50 open issues, and each one named i<n>: `wanted <n> <login> <open|closed> <time>`, `wbody`, `wsay`, as `body` and `say`. An
    # issue named that is on GitHub no more, which GitHub answers with a refusal of the whole, is `wanted <n> - closed -`, and the rest is read without it
    for _cn in "$@"; do chnum "${_cn#i}"; done; chome; : > "$W/chx"; while :; do
    { printf 'query { repository(owner: "%s", name: "%s") { main: ref(qualifiedName: "refs/heads/main") { target { oid } }\n' "${HM%%/*}" "${HM#*/}"; echo "open: pullRequests(first: 30, states: [OPEN], orderBy: {field: CREATED_AT, direction: ASC}) { totalCount nodes { $CHF } }"
      echo "done: pullRequests(first: 20, states: [MERGED, CLOSED], orderBy: {field: UPDATED_AT, direction: DESC}) { nodes { $CHF } }"; echo "asks: issues(first: 50, states: [OPEN], orderBy: {field: CREATED_AT, direction: ASC}) { nodes { $CHI } }"
      for _cn in "$@"; do case $_cn in i*) grep -q "^wanted	${_cn#i}	" "$W/chx" || echo "$_cn: issue(number: ${_cn#i}) { $CHI }" ;; *) echo "p$_cn: pullRequest(number: $_cn) { $CHF }" ;; esac; done; echo '} }'; } > "$W/chq"
    ghc api graphql -F "query=@$W/chq" --jq "$CHQ" > "$W/chl" 2> "$W/che" && grep -q '^main	' "$W/chl" && break
    _cn=$(sed -n 's/.*Could not resolve to an Issue with the number of \([0-9][0-9]*\).*/\1/p' "$W/che" | head -n 1); [ -n "$_cn" ] && ! grep -q "^wanted	$_cn	" "$W/chx" || gref "the changes in $HM could not be read: $(ghwhy "$W/che")"
    printf 'wanted\t%s\t-\tclosed\t-\n' "$_cn" >> "$W/chx"; done; cat "$W/chl" "$W/chx"; exit 0 ;;

  change-fetch)   # R13: change-fetch <n> <head> <bare repository>: that change's head there, as refs/change/<n>, never in the project
    [ $# -eq 3 ] && [ -d "$3" ] || usage; chnum "$1"; chome; chaddr; gn git --git-dir="$3" fetch -q --no-tags "$HU" "+refs/pull/$1/head:refs/change/$1" 2> "$W/hfe" || gref "the change #$1 could not be fetched from $HM: $(ghwhy "$W/hfe")"
    [ "$(git --git-dir="$3" rev-parse "refs/change/$1^{commit}")" = "$2" ] || gref "the change #$1 has moved since it was read"; exit 0 ;;

  change-put)   # R10: change-put <branch> <commit> <body file> [<n>], in a spec folder: the branch pushed first, over nothing, or with <n> over that open change's
    # own head, then the pull request made or its body written, the body's first line its title: a stop between is read as no whole change (S-4). The same
    # call again goes on. Prints `change #<n>`
    [ $# -ge 3 ] && [ $# -le 4 ] && [ -s "$3" ] || usage; [ -f .vid/spec-folder ] || gref 'a change is handed in from a spec folder'; case $1 in vid-change/?*) git check-ref-format "refs/heads/$1" || usage ;; *) usage ;; esac; TPF=$(head -n 1 "$3")
    case $TPF in 'vid: change — '?*) ;; *) usage ;; esac; _cm=$(git rev-parse -q --verify "$2^{commit}") || gref "$2 is no commit here"; chome; chaddr; _cn=${4:-}
    _co=$(gn git ls-remote "$HU" "refs/heads/$1" 2> "$W/hfe") || gref "$HM could not be read: $(ghwhy "$W/hfe")"; _co=${_co%%	*}
    if [ -n "$_cn" ]; then chnum "$_cn"; _cv=$(ghc pr view "$_cn" -R "$HM" --json state,headRefName,author --jq '[.state, .headRefName, (.author.login // "-")] | @tsv' 2> "$W/che") || gref "the change #$_cn could not be read: $(ghwhy "$W/che")"
      [ "$_cv" = "$(printf 'OPEN\t%s\t%s' "$1" "$(ghme)")" ] || gref "the change #$_cn is not an open one of yours on $1: hand the change in as a new one"
    elif [ -n "$_co" ] && [ "$_co" != "$_cm" ]; then gref "$HM holds another change on $1"; fi
    [ "$_co" = "$_cm" ] || { gct 'git push'; git -c core.hooksPath=/dev/null push -q "--force-with-lease=refs/heads/$1:$_co" "$HU" "$_cm:refs/heads/$1" 2> "$W/hpe" || { : > "$W/netfail"; gref "the change could not be pushed to $HM: $(ghwhy "$W/hpe")"; }; }
    if [ -z "$_cn" ]; then _cn=$(ghc pr create -R "$HM" --head "$1" --base main --title "$TPF" --body-file "$3" 2> "$W/che" | num_of_url); [ -n "$_cn" ] && { echo "change #$_cn"; exit 0; }
      _cn=$(sed -n 's#^.*/pull/\([0-9][0-9]*\).*$#\1#p' "$W/che" | head -n 1); [ -n "$_cn" ] && grep -q 'already exists' "$W/che" || gref "the branch is pushed, the pull request could not be made: $(ghwhy "$W/che")"; fi
    ghc pr edit "$_cn" -R "$HM" --title "$TPF" --body-file "$3" > /dev/null 2> "$W/che" || gref "the change #$_cn could not be written: $(ghwhy "$W/che")"; echo "change #$_cn"; exit 0 ;;

  change-say)   # R12 to R14: change-say <n> <file> [--close]: one comment on a change, then with --close the change closed; `-` for the file, with --close: closed alone
    [ $# -ge 2 ] && { [ -s "$2" ] || [ "$2:${3:-}" = -:--close ]; } || usage; chnum "$1"; [ $# -eq 2 ] || [ "$#:$3" = 3:--close ] || usage; chome; [ "$2" = - ] || ghc pr comment "$1" -R "$HM" --body-file "$2" > /dev/null 2> "$W/che" || gref "the change #$1 could not be answered: $(ghwhy "$W/che")"
    [ $# -eq 2 ] || ghc pr close "$1" -R "$HM" > /dev/null 2> "$W/che" || gref "the change #$1 is answered, and could not be closed: $(ghwhy "$W/che")"; exit 0 ;;

  ask-put)   # THREE-LAYERS-3, R3: ask-put <body file> [<n>], the planner's: the request S-12, an issue of the home. The one that holds the same `request:` line, opened by a login that is
    # or was in charge, or the one numbered, is written again, and opened again; else it is made. Prints `asked #<n> <sent>`:
    # the count of the file, but one higher than the issue's where the issue has it already with other words, a post nobody logged. An issue numbered that is gone is made anew
    [ $# -ge 1 ] && [ $# -le 2 ] && [ -s "$1" ] && [ ! -f .vid/spec-folder ] || usage; TPF=$(head -n 1 "$1"); case $TPF in 'vid: wanted — '?*) ;; *) usage ;; esac; _cq=$(sed -n '/^[[:space:]]*$/q; s/^request: //p' "$1" | head -n 1); [ -n "$_cq" ] || usage; [ -z "${2:-}" ] || chnum "$2"; chome; _ck=$(sed -n '/^[[:space:]]*$/q; s/^sent: //p' "$1" | head -n 1); chnum "$_ck"
    # the text as one line, its sent: and at: left out, to be held against the issue's
    awk '{ sub(/\r$/, "") } !b && /^$/ { b = 1 } !b && /^(sent|at): / { next } { s = s (NR > 1 ? "\001" : "") $0 } END { sub(/\001+$/, "", s); print s }' "$1" > "$W/chb"
    { printf 'query { repository(owner: "%s", name: "%s") { main: ref(qualifiedName: "refs/heads/main") { target { oid } }\n' "${HM%%/*}" "${HM#*/}"; for _cn in 'ASC states: [OPEN]' 'DESC states: [OPEN, CLOSED]'; do echo "$(lc "${_cn%% *}"): issues(first: 50, ${_cn#* }, orderBy: {field: CREATED_AT, direction: ${_cn%% *}}) { nodes { number state body author { login } } }"; done
      [ -z "${2:-}" ] || echo "one: issue(number: $2) { number state body author { login } }"; echo '} }'; } > "$W/chq"
    ghc api graphql -F "query=@$W/chq" --jq '.data.repository | [.asc.nodes[], .desc.nodes[], (.one // empty)] | unique_by(.number) | .[] | [(.number | tostring), (.author.login // "-"), .state, ([(.body // "" | gsub("\r"; "") | split("\n\n")[0] | split("\n")[]) | select(startswith("request: "))][0] // "-"), ((.body // "" | gsub("\r"; "") | split("\n\n")) as $p | ([$p[0] // "" | split("\n")[] | select(startswith("sent: "))][0] // "sent: 0" | ltrimstr("sent: ")),
      ([[$p[0] // "" | split("\n")[] | select((startswith("sent: ") or startswith("at: ")) | not)] | join("\n")] + $p[1:] | join("\n\n") | sub("\n+$"; "") | gsub("\n"; "\u0001") | gsub("\t"; "\u0002")))] | join("\t")' > "$W/chl" 2> "$W/che" || {
      [ -z "${2:-}" ] || ! grep -q "Could not resolve to an Issue with the number of $2" "$W/che" || { sh "$0" ask-put "$1"; exit $?; }; gref "the requests in $HM could not be read: $(ghwhy "$W/che")"; }
    hkey .vid/tw/in-charge | cut -d' ' -f2 > "$W/chi"; _cn=$(awk -F'\t' -v q="request: $_cq" -v n="${2:-}" 'FILENAME == ARGV[1] { L[tolower($1)] = 1; next } (tolower($2) in L) && ($4 == q || $1 == n) { if (x == "" || $1 == n) x = $1 " " $3 } END { print x }' "$W/chi" "$W/chl")
    if [ -n "$_cn" ]; then _co=$(awk -F'\t' -v n="${_cn% *}" '$1 == n { print $5 }' "$W/chl"); case $_co in ''|*[!0-9]*) _co=0 ;; esac; awk -F'\t' -v n="${_cn% *}" '$1 == n { gsub(/\002/, "\t", $6); print $6 }' "$W/chl" | cmp -s - "$W/chb" || _co=$((_co + 1)); [ "$_co" -le "$_ck" ] || _ck=$_co; fi
    awk -v k="$_ck" '/^[ \t]*$/ { b = 1 } !b && /^sent: / { $0 = "sent: " k } { print }' "$1" > "$W/chs"; set -- "$W/chs"
    if [ -z "$_cn" ]; then _cn=$(ghc issue create -R "$HM" --title "$TPF" --body-file "$1" 2> "$W/che" | num_of_url); [ -n "$_cn" ] || gref "the request could not be posted in $HM: $(ghwhy "$W/che")"
    else ghc issue edit "${_cn% *}" -R "$HM" --title "$TPF" --body-file "$1" > /dev/null 2> "$W/che" || gref "the request #${_cn% *} could not be written: $(ghwhy "$W/che")"
      [ "${_cn#* }" = OPEN ] || ghc issue reopen "${_cn% *}" -R "$HM" > /dev/null 2> "$W/che" || gref "the request #${_cn% *} could not be opened again: $(ghwhy "$W/che")"; fi; echo "asked #${_cn% *} $_ck"; exit 0 ;;

  ask-say)   # THREE-LAYERS-3, R5, R7: ask-say <n> <file>, in a spec folder: one comment on a request, S-13. ask-say <n> --close, the planner's: the request is over, S-14
    [ $# -eq 2 ] || usage; chnum "$1"; if [ "$2" = --close ]; then [ ! -f .vid/spec-folder ] || gref 'a request is closed by the planner alone'; chome; ghc issue close "$1" -R "$HM" > /dev/null 2> "$W/che" || gref "the request #$1 could not be closed: $(ghwhy "$W/che")"
    else [ -s "$2" ] && [ -f .vid/spec-folder ] || usage; chome; ghc issue comment "$1" -R "$HM" --body-file "$2" > /dev/null 2> "$W/che" || gref "the request #$1 could not be answered: $(ghwhy "$W/che")"; fi; exit 0 ;;

  state-move)   # RECORDS-REPO R2 (docs/specs/RECORDS-REPO-SPEC.md §3): the records moved from the spec repository to one of their own,
    # state-move <owner/name> --words "<the owner's yes>"; state-move alone goes on with one that stopped, --start as a call's start does, holding
    # no lock. The order: the old place held and current; the new repository; the line `state-move` and a save to the old place (MO); its copy at
    # the new, read back; the old lock dated ahead under the new place's name; the setting and `state-moved`; the lock, a save (MN) and its
    # read back at the new; only then the old place's console and its records branch removed, each over the head read, the records when MN holds it; `state-cleared`. A stop anywhere: where it was is
    # worked out from the lines, the setting and the two places, and what is not proved is done again. $W/mph, the step reached: a failure
    # before 6 or from 10 on, its line kept, leaves one place whole and open: exit 4; between, exit 1, as any refusal before the line
    MT=''; MW=''; MB=''; case ${1:-} in ''|--words) ;; --start) MB=1; shift ;; *) MT=$1; shift ;; esac
    if [ "${1:-}" = --words ] && [ -n "$MT" ]; then MW=$(printf '%s' "${2:-}" | tr '\t\n\r' '   ' | tr '"' "'"); shift; [ $# -eq 0 ] || shift; fi; [ $# -eq 0 ] || usage
    VID_CALLER=state-move; export VID_CALLER   # every script it runs reads the mode on record, in /vid mode's own start too
    tw; [ ! -d .vid/landing ] || gref 'a landing stopped before it ended (.vid/landing): run sh checks/land.sh recover first'
    MU=$(mvup) || MU=''; if [ -n "$MT" ]; then
      [ -n "$(printf %s "$MW" | tr -d ' ')" ] || gref "the records are moved only on the owner's yes (state-move $MT --words \"<their words>\") — nothing made"
      printf %s "$MT" | grep -Eq '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$' || gref "$MT is not <owner>/<name>"
      [ "$(lc "$MT")" != "$(lc "$(twkey spec-home)")" ] || gref "$MT is the spec's home (spec-home:): ViD's records go to a repository of their own"
      if [ -n "$MU" ]; then [ "$(lc "${MU%% *}")" = "$(lc "$MT")" ] || gref "the move to ${MU%% *} is under way: it goes on at the next start, or by sh checks/github.sh state-move; the records have one new place"
      else _cs=$(recrepo); MNS=''; if [ -n "$_cs" ] && [ ! -f .vid/state-at ] && [ "$(lc "$_cs")" = "$(lc "$MT")" ]; then oldrec "$SPEC"; [ -z "$OLDR" ] || MNS=1; fi   # named here before this folder knew of the records saved at the old place (state-setup refused it)
        [ -n "$MNS" ] || { ! manual || gref 'in GitHub manual the records have a repository of their own already'; [ -z "$_cs" ] || gref "ViD's records are already in their own repository, $_cs"; }
        [ -n "$SPEC" ] || gref '.vid/tw/settings names no spec-repo: there is no old place to move from'
        [ "$(lc "$MT")" != "$(lc "$REPO")" ] && [ "$(lc "$MT")" != "$(lc "$SPEC")" ] || gref "$MT is the code or the spec repository: ViD's records go to a repository of their own"; MU="$MT $SPEC"
        [ -z "$MNS" ] || { sed '/^state-repo:/d' .vid/tw/settings > "$W/st" && put .vid/tw/settings < "$W/st"; } || gref 'the setting could not be put back'; fi
    elif [ -z "$MU" ]; then echo 'ViD github: no move of the records is under way'; exit 0; fi
    MT=${MU%% *}; MF=${MU#* }; MLR=refs/heads/vid-state/lock; MRR=refs/heads/vid-state/records; MCR=refs/heads/vid-state/console; RP=$W/mv; git init -q "$RP"; VR=$(vrec) || gref 'the saved records could not be kept locally (vid-records.git)'
    MET=$(git hash-object -t tree /dev/null); MFL=0; mp() { [ "$1" -ge "$MFL" ] || set -- "$MFL"; echo "$1" > "$W/mph"; }   # MFL 10: the new place was proved by an earlier act, so no step here leaves it unproved
    # each mref is read with || exit 1: a place that cannot be read is never read as an empty one
    mref() { _ml=$(gn git ls-remote "$1" "$2" 2>/dev/null) || gref "${3:-a place of the records} could not be read (git ls-remote)"; printf '%s' "$_ml" | cut -f1; }   # mref <url> <ref> [<name>]: its commit, or nothing
    mhave() { git --git-dir="$VR" cat-file -e "$1^{commit}" 2>/dev/null || { gn git --git-dir="$VR" fetch -q "$2" "$MRR" 2>/dev/null && git --git-dir="$VR" cat-file -e "$1^{commit}" 2>/dev/null; }; }   # mhave <commit> <url>: that commit of the records with its history, here
    mdo() { sh "$0" "$@" > "$W/mdo" 2>&1 || { _mr=$?; sed 's/^/    /' "$W/mdo" | sed '$d'; gref "$(tail -n 1 "$W/mdo" | sed 's/^ViD github: refused — //')"; }; }   # a subcommand of this script, its refusal this act's
    mno() { : > "$W/mno"; gref "$1"; }   # refused wherever it stands, exit 1: this is not the move the two places are in
    # mback <commit>: the new place's records read back into an empty repository: the branch at that commit, every file and the history whole (git
    # checks each object it takes in), its files those this folder holds of it
    mback() { mhave "$1" "$SU" || gref "the records at $MT could not be read"; rm -rf "$W/mb"; git init -q --bare "$W/mb"; gn git --git-dir="$W/mb" fetch -q "$SU" "$MRR" 2>/dev/null && [ "$(git --git-dir="$W/mb" rev-parse FETCH_HEAD)" = "$1" ] &&
      [ "$(git --git-dir="$W/mb" rev-parse "$1^{tree}")" = "$(git --git-dir="$VR" rev-parse "$1^{tree}")" ] || gref "the records at $MT could not be read back as they were sent"; }
    # mcopy <commit>: it, with all its history, at the new place's records branch, never forced, and read back
    mcopy() { gn git ls-remote --heads "$SU" > "$W/lh" 2> "$W/lhe" || gref "the branches of $MT could not be read: $(ghwhy "$W/lhe")"; [ -s "$W/lh" ] || emain
      [ -n "$1" ] || return 0; gct 'git push'; git --git-dir="$VR" push -q "$SU" "$1:$MRR" 2> "$W/e" || { sed 's/^/    /' "$W/e"; gref "the records could not be copied to $MT"; }; mback "$1"; }
    # mhold: the lock where the settings name it now: the run's, when this session holds it (renewed), else taken, to be freed at the end ($W/mfr)
    mhold() { stloc; _mu=$(rurl "$ST") || gref "no access to $ST"; _mi=${CLAUDE_CODE_SESSION_ID:-$(cat .vid/lock-session 2>/dev/null)}; _mk=''
      if [ -z "$MB" ] && [ -n "$_mi" ]; then if [ -n "${MHD:-}" ]; then sh "$0" lock-take "$_mi" > "$W/mdo" 2>&1 && _mk=1; else
          gn git ls-remote "$_mu" "$MLR" > "$W/mll" 2>/dev/null || gref "the lock at $ST could not be read"; if [ -s "$W/mll" ] && gn git -C "$RP" fetch -q "$_mu" "$MLR" 2>/dev/null && [ "$(git -C "$RP" show FETCH_HEAD:lock | sed -n 's/^session: //p')" = "$_mi" ]; then mdo lock-renew; _mk=1; fi; fi; fi
      if [ -n "$_mk" ]; then MHD=1; return 0; fi
      sh "$0" lock-take "${CLAUDE_CODE_SESSION_ID:-move-$$-$(date +%s)}" > "$W/mdo" 2>&1 || gref "the run is open in another session: $(tail -n 1 "$W/mdo" | sed 's/^ViD github: refused — //')"; : > "$W/mfr"; }
    # mln: the line of the move under way, or nothing; mwd: the owner's words it holds; mwds: refused with none, the way to give them named
    mln() { awk '$1 == "state-move" { l = $0 } $1 == "state-cleared" { l = "" } END { if (l != "") print l }' .vid/tw/log 2>/dev/null; }
    mwd() { mln | sed -n 's/^state-move .* words="\(.*\)" at=[^ ]*$/\1/p'; }
    mwds() { [ -n "$(mwd)" ] || gref "the owner's yes to this move is not on record: sh checks/github.sh state-move $MT --words \"<their words>\" records it and goes on"; }
    mset() { mwds
      [ "$(lc "$(skey state-repo)")" = "$(lc "$MT")" ] || sh "$HERE/planner.sh" setup state-repo "$MT" --words "$(mwd)" > "$W/mdo" 2>&1 || gref "the setting could not be written: $(tail -n 1 "$W/mdo")"
      awk '$1 == "state-move" { f = 0 } $1 == "state-moved" { f = 1 } END { exit !f }' .vid/tw/log || twlog "state-moved to=$MT from=$MF head=${MO:-none} at=$(now)"; }
    # mpast: from 7 on the new place must stand: made again under the same name, and the records copied again, when it is gone while the old stands
    mpast() { OTHR=no; rc=0; rurl "$MT" > /dev/null 2>&1 && ghc repo view "$MT" --json name --jq .name > /dev/null 2>&1 || mkrepo state-repo "$MT" || rc=$?; [ "$rc" = 0 ] || gref "the repository $MT could not be made again"; stpriv "$MT"
      _mh=$(mref "$SU" "$MRR" "$MT") || exit 1; if [ -z "$_mh" ] && [ -n "$MO" ]; then mhave "$MO" "$MOU" || gref "the records at $MF could not be read"; _mc=$MO; _ms=$(cat .vid/state-at 2>/dev/null || true)
        [ -z "$_ms" ] || ! git --git-dir="$VR" merge-base --is-ancestor "$MO" "$_ms" 2>/dev/null || _mc=$_ms; mcopy "$_mc"; fi; }
    # mdate [<the old lock's commit, as read>]: the old lock dated ahead under the new place's name, over that commit alone, and read back
    mdate() { printf 'session: the-records-moved-to-%s\nmachine: -\nat: 4102444800\nafter: %s\n' "$MT" "${1:--}" > "$RP/lock"; git -C "$RP" -c core.longpaths=true add lock
      _lc=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid git -C "$RP" commit-tree "$(git -C "$RP" write-tree)" -m 'ViD lock: the records moved') || gref 'the old lock could not be dated ahead'
      _lp=0; gct 'git push'; git -C "$RP" push -q "--force-with-lease=$MLR:${1:-}" "$MOU" "$_lc:$MLR" 2> "$W/e" || _lp=1; [ "$_lp" = 1 ] || { mp 6; rm -f "$W/mfr"; }
      _ll=$(gn git ls-remote "$MOU" "$MLR" 2>/dev/null) || { mp 6; gref "the lock at $MF could not be read after it was dated ahead"; }; [ "$(printf '%s' "$_ll" | cut -f1)" = "$_lc" ] || gref "the lock at $MF could not be dated ahead: $(ghwhy "$W/e")"; mp 6; rm -f "$W/mfr"; }
    # mopen: this folder's setting is the new place, and the old lock ($W/mll, $W/mva) does not say so: the old place is open. A live run there goes first; records
    # saved there that this folder does not hold are never left behind unproved; else it is closed again, or, with neither branch left there, as someone removed them, left so
    mopen() { _ll=$(cut -f1 "$W/mll"); if [ -n "$_ll" ]; then _ls=$(git --git-dir="$W/mva" show FETCH_HEAD:lock | sed -n 's/^session: //p'); _la=$(git --git-dir="$W/mva" show FETCH_HEAD:lock | sed -n 's/^at: //p')
        [ "$_ls" = - ] || [ $(($(date +%s) - ${_la:-0})) -ge "${VID_LOCK_COLD:-900}" ] || mno "a run is open at $MF ($_ls): when it has ended, the next start here goes on with the move"; fi
      [ -n "$MO$_ll" ] || return 0; if [ -n "$MO" ] && [ "$MFL" != 10 ]; then mhave "$MO" "$MOU" || gref "the records at $MF could not be read"
        git --git-dir="$VR" merge-base --is-ancestor "$MO" "$(cat .vid/state-at 2>/dev/null)" 2>/dev/null || mno "$MF holds records this folder does not have: run /vid:vid-run $MF in an empty folder, whose start ends the move with them"; fi
      mdate "$_ll"; mp 7; }
    # mthere: before anything is copied, the old place held: the new one may hold all of it already, or be proved from another folder. Then nothing is copied (MPR);
    # with records at each that the other lacks, refused; and, wherever it stands, when it exists or may and cannot be read: the old place may be the stale one
    mthere() { MPR=''; _mu="the records at $MT could not be read, and may be the newer ones: nothing goes on at $MF until they are"; _mrc=0; SU=$(rlook "$MT") || _mrc=$?; [ "$_mrc" != 3 ] || return 0; [ "$_mrc" = 0 ] || mno "$_mu"
      _mh=$(mref "$SU" "$MRR" "$MT") || mno "$_mu"; [ -n "$_mh" ] || return 0; mhave "$_mh" "$SU" || mno "$_mu"
      _mb=${MO:-$(cat .vid/state-at 2>/dev/null || true)}; [ -n "$_mb" ] && [ "$_mb" != "$_mh" ] || return 0; [ -z "$MO" ] || mhave "$MO" "$MOU" || gref "the records at $MF could not be read"
      git --git-dir="$VR" merge-base "$_mb" "$_mh" > /dev/null 2>&1 || return 0   # of another project: the others'-content check refuses it
      _mc=''; [ -z "$MO" ] || ! git --git-dir="$VR" merge-base --is-ancestor "$MO" "$_mh" 2>/dev/null || _mc=1   # _mc: the old place's head is an earlier one of the new place's: put back by hand, or left where the move was proved
      [ -n "$_mc" ] || git --git-dir="$VR" show "$_mh:tw/settings" 2>/dev/null | grep -qxiF "state-repo: $MT" || return 0
      [ -n "$_mc" ] || [ -z "$MO" ] || mno "$MF and $MT each hold records the other lacks: look at both, remove the branch vid-state/records by hand at the one to give up, and the next start goes on with the other"; MPR=1; mp 6; }
    mgo() { mp 1; MO=''; MPR=''; grep -q "^spec-repo $MF " .vid/tw/log 2>/dev/null || [ "$(lc "$MF")" != "$(lc "$SPEC")" ] || mdo spec-setup --make-only
      MP=1; if [ "$(lc "$(skey state-repo)")" = "$(lc "$MT")" ]; then MP=8
        if SU=$(rurl "$MT" 2>/dev/null) && rm -rf "$W/mb" && git init -q --bare "$W/mb" && gn git --git-dir="$W/mb" fetch -q --depth=1 "$SU" "$MRR" 2>/dev/null && git --git-dir="$W/mb" show FETCH_HEAD:tw/settings 2>/dev/null | grep -qxiF "state-repo: $MT"; then MFL=10; fi; fi
      [ "$MP" = 1 ] || mp 7; MOU=$(rurl "$MF") || gref "no access to $MF"; MO=$(mref "$MOU" "$MRR" "$MF") || exit 1; gn git ls-remote "$MOU" "$MLR" > "$W/mll" 2>/dev/null || gref "the lock at $MF could not be read"; _mn=$(mvat "$MOU" "$W/mll") || gref "the lock at $MF could not be read"
      if [ -n "$_mn" ]; then [ "$(lc "$_mn")" = "$(lc "$MT")" ] || mno "$(mvsay "$_mn")"; mp 7; [ "$MP" = 8 ] || MP=7; elif [ "$MP" = 8 ]; then mopen; fi
      if [ "$MP" = 1 ]; then
        mhold; MO=$(mref "$MOU" "$MRR" "$MF") || exit 1; mthere; if [ -z "$MPR" ]; then _ms=$(cat .vid/state-at 2>/dev/null || true); _mkl=$(mln)   # 1: held, and this folder the newest
        if [ "$MO" != "$_ms" ] && [ -n "$MO" ]; then [ -z "${MHD:-}" ] || gref "this folder's records are not the saved records' head ($MO) while this session holds the run's lock"; mdo state-restore
          _mu=$(mvup) || _mu=''; [ -z "$_mu" ] || [ "$(lc "${_mu%% *}")" = "$(lc "$MT")" ] || mno "the move to ${_mu%% *} is under way: it goes on at the next start, or by sh checks/github.sh state-move; the records have one new place"   # the records restored may hold a move's line this folder had not seen
          [ -z "$_mkl" ] || [ -n "$(mwd)" ] || twlog "$_mkl"; fi   # nor do they drop this folder's own line, or its words: the save that held it was refused, and another folder saved since
        [ -n "$MW" ] || mwds
        mp 2; OTHR=move; rc=0; mkrepo state-repo "$MT" || rc=$?; [ "$rc" != 2 ] || gref "$MT exists and is not private: ViD's records go only to a private repository; make it private, or name another"
        [ "$rc" = 0 ] || gref "the repository $MT could not be made"; stpriv "$MT"; mcopy ''
        mp 3; [ -n "$(mwd)" ] || twlog "state-move to=$MT from=$MF words=\"$MW\" at=$(now)"; if [ -n "$MO" ]; then mdo state-save; MO=$(cat .vid/state-at); fi
        mp 4; if [ -n "$MO" ]; then mhave "$MO" "$MOU" || gref "the records at $MF could not be read"; stpriv "$MT"; mcopy "$MO"; fi; fi   # 4, 5
        mdo lock-renew; _mh=$(mref "$MOU" "$MRR" "$MF") || exit 1; [ "$_mh" = "$MO" ] || gref "another save reached $MF during the move"   # 6
        _lk=$(cat .vid/lock-at); mdate "${_lk%% *}"; fi
      if [ "$MP$MPR" != 1 ] && [ -n "$MW" ] && [ -z "$(mwd)" ]; then twlog "state-move to=$MT from=$MF words=\"$MW\" at=$(now)"; fi   # a folder left behind, where the owner names the place its old lock names; or a line saved with no words
      mpast; mp 7; mset; mp 8; mhold   # 7, 8
      _mh=$(mref "$SU" "$MRR" "$MT") || exit 1; if [ -n "$_mh" ] && [ "$_mh" != "$(cat .vid/state-at 2>/dev/null)" ]; then mdo state-restore; fi
      if ! mvup > /dev/null; then [ "$(lc "$(skey state-repo)")" = "$(lc "$MT")" ] || gref "the records at $MT do not name it as their place"; mp 12; return 0; fi   # ended from another folder: this one is brought up to date
      mset; mp 9; mdo state-save; MN=$(cat .vid/state-at); mback "$MN"   # 9, 10
      [ "$(lc "$(git --git-dir="$W/mb" show "$MN:tw/settings" | sed -n 's/^state-repo:[[:space:]]*//p' | head -n 1)")" = "$(lc "$MT")" ] && [ "$(git --git-dir="$W/mb" show "$MN:home.head" | head -n 1)" = "$(git rev-parse HEAD)" ] || gref "the records at $MT are not this project's with their new place"
      # 11: the old place's console first (LIVE-PANELS §4), so a move ends only with it gone; then the old records, only over the head read, and only one the new place holds
      mp 10; _ml=$(gn git ls-remote "$MOU" "$MRR" "$MCR" 2>/dev/null) || gref "$MF could not be read (git ls-remote)"; _mh=$(printf '%s\n' "$_ml" | awk -v r="$MRR" '$2 == r { print $1 }'); _mq=$(printf '%s\n' "$_ml" | awk -v r="$MCR" '$2 == r { print $1 }')
      if [ -n "$_mq" ]; then gct 'git push'; git -C "$RP" push -q "--force-with-lease=$MCR:$_mq" "$MOU" ":$MCR" 2> "$W/e" || gref "ViD's old console at $MF could not be removed: $(ghwhy "$W/e")"; fi
      if [ -n "$_mh" ]; then
        mhave "$MN" "$SU" || gref "the records at $MT could not be read"
        if ! git --git-dir="$VR" merge-base --is-ancestor "$_mh" "$MN" 2>/dev/null; then rm -rf "$W/mo1"; git init -q --bare "$W/mo1"; gn git --git-dir="$W/mo1" fetch -q "$MOU" "$MRR" 2>/dev/null || gref "the records at $MF could not be read"
          [ "$(git --git-dir="$W/mo1" rev-parse 'FETCH_HEAD^{tree}')" = "$MET" ] || gref "$MF still holds records the new place does not have; they were not removed: look at the branch vid-state/records there and, once nothing in it is needed, remove that branch by hand; the next start then ends the move"; _mh=''; : > "$W/mdf"; fi; fi
      if [ -n "$_mh" ]; then gct 'git push'; if ! git -C "$RP" push -q "--force-with-lease=$MRR:$_mh" "$MOU" ":$MRR" 2> "$W/e"; then grep -qi 'delete the current branch\|default branch' "$W/e" || gref "the old records branch at $MF could not be removed: $(ghwhy "$W/e")"
          # GitHub never deletes a default branch: it is left at one commit with no files, so the records are in no branch there
          _me=$(git -C "$RP" hash-object -w -t tree /dev/null) && _me=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid git -C "$RP" commit-tree "$_me" -m 'ViD records: moved') || gref "the old records branch at $MF could not be emptied"
          gct 'git push'; git -C "$RP" push -q "--force-with-lease=$MRR:$_mh" "$MOU" "$_me:$MRR" 2> "$W/e" || gref "the old records branch at $MF could not be emptied: $(ghwhy "$W/e")"; : > "$W/mdf"; fi
        _ml=$(mref "$MOU" "$MRR" "$MF") || exit 1; [ "$_ml" = "$([ ! -f "$W/mdf" ] || echo "$_me")" ] || gref "the old records branch at $MF could not be read as removed"; fi
      mp 11; twlog "state-cleared from=$MF at=$(now)"; mdo state-save; mp 12; }   # 12
    ( mgo ) > "$W/mo" 2>&1; rc=$?; PH=$(cat "$W/mph" 2>/dev/null || echo 1)
    [ ! -f "$W/mfr" ] || sh "$0" lock-free > "$W/lf" 2>&1 || { echo "the lock this act took could not be freed: $(tail -n 1 "$W/lf")" >> "$W/mo.l"; }
    if [ "$rc" = 0 ]; then [ ! -s "$W/mo.l" ] || cat "$W/mo.l" >&2
      echo "ViD github: The records are now in $MT, private. $(if [ -f "$W/mdf" ]; then echo "Their branch at $MF is that repository's default branch, which GitHub never deletes: it holds no files now."; else echo "Their branch is removed from $MF."; fi) To go on from another folder: /vid:vid-run $MT."; exit 0; fi
    sed '$d' "$W/mo" >&2; [ ! -s "$W/mo.l" ] || cat "$W/mo.l" >&2; WY=$(tail -n 1 "$W/mo" | sed 's/^ViD github: refused — //')
    [ ! -f "$W/mno" ] || gref "$WY"; [ "$PH" -ge 10 ] || mvup > /dev/null || gref "$WY"
    if [ "$PH" -lt 6 ]; then echo "ViD github: the records are not moved to $MT yet and stay in $MF: $WY; the next start goes on with it" >&2; exit 4; fi
    if [ "$PH" -ge 10 ]; then echo "ViD github: the records are in $MT, whole; the move is not ended: $WY" >&2; exit 4; fi
    gref "the move of the records to $MT stopped between its two places: $WY. Nothing runs until it ends: the next start goes on with it" ;;

  lock-take|lock-renew|lock-free)   # v0.26.10.25.1 (R7): vid-state/lock, one parentless commit: session, machine, time (call-cost part 4: and the lock it replaces). Pushed with a lease on what was read, so of two takers one wins. VID_LOCK_COLD (900 seconds)
    LW=''; [ "$CMD $*" != 'lock-renew --wait' ] || { LW=1; NOAUTH=yes; shift; }   # CALL-COST §5.4 (part 8): the wait's renewal (above)
    tw; stloc; SU=''; [ -z "$LW" ] || SU=$(awk -v s="$ST" '$1 == s { print $2; exit }' .vid/round/state-url 2>/dev/null)
    [ -n "$SU" ] || { SU=$(rurlp "$ST") || gref "no access to $ST"; [ ! -d .vid ] || { mkdir -p .vid/round && echo "$ST $SU" > .vid/round/state-url; } 2>/dev/null || :; }; LR=refs/heads/vid-state/lock; ME=${CLAUDE_CODE_SESSION_ID:-$(cat .vid/lock-session 2>/dev/null)}; LS=''; LA=0; RP=$W/l; git init -q "$RP"
    LK=$(cat .vid/lock-at 2>/dev/null || true); LKC=${LK%% *}; LKS=''; case $LK in *' '*) LKS=${LK#* } ;; esac
    # lpush: the lock pushed; its after: line, the lock it replaces (- for none), so each push is a new commit and a ref GitHub moves,
    # whatever the clock: a renewal in the same second as the last push of the lock was the same commit, a push that wrote nothing
    lpush() { printf 'session: %s\nmachine: %s\nat: %s\nafter: %s\n' "$1" "$(hostname)" "$(date +%s)" "${LO:--}" > "$RP/lock"; git -C "$RP" -c core.longpaths=true add lock; C=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid git -C "$RP" commit-tree "$(git -C "$RP" write-tree)" -m 'ViD lock'); gct 'git push'; git -C "$RP" push -q "--force-with-lease=$LR:$LO" "$SU" "$C:$LR" 2>/dev/null || return 1; printf '%s %s\n' "$C" "$1" | put .vid/lock-at || :; lkeep "$C"; }   # FP-P2 REC-1: the lock this folder pushed last, so a save reads it without a fetch
    # RUN-CLOSED. lwho: the two processes that tell whether the lock's conversation lives, the nearest claude above this script and the command
    # of its that runs this, each `<pid> TAB <start>` (lib.sh pstamp), after the computer; nothing when none is found (another shell, or a system whose
    # ps does not show them). lpush keeps it beside the lock's commit in .vid/round/lock-proc.
    # lgone: of the lock read, `gone` when both have ended, `runs <pid>` while one lives, `unknown` when nothing says; `away` when this
    # folder on this computer did not push it last, where nothing is concluded and no word opens it
    # lhost: the computer, since its last start: two of one name that share a synced folder are told apart, and a container or a sandbox sees processes of its own alone
    lhost() { _hb=''; if [ -r /proc/sys/kernel/random/boot_id ]; then read -r _hb < /proc/sys/kernel/random/boot_id; _hb="$_hb/$(readlink /proc/self/ns/pid 2>/dev/null)"; else _hb=$(sysctl -n kern.bootsessionuuid 2>/dev/null); fi; printf '%s/%s\n' "$(hostname)" "$_hb"; }
    lwho() { _lw=$(ps -Awwo pid=,ppid=,comm= 2>/dev/null | awk -v p="$$" '{ i = $1; P[i] = $2; $1 = ""; $2 = ""; sub(/^ +/, ""); sub(/^.*\//, ""); C[i] = $0 }
        END { for (k = 0; k < 60 && (p in P) && p > 1; k++) { if (C[p] == "claude") { print p, c; exit } c = p; p = P[p] } }')
      case $_lw in *' '[0-9]*) ;; *) return 0 ;; esac; _lx=$(pstamp "${_lw%% *}"); _ly=$(pstamp "${_lw#* }"); [ -n "$_lx" ] && [ -n "$_ly" ] || return 0
      printf '%s\t%s\t%s\t%s\t%s\n' "$(lhost)" "${_lw%% *}" "$_lx" "${_lw#* }" "$_ly"; }
    # written whole in one line, with no rename: half of it is no record, so nothing is concluded from it (lgone counts its fields)
    lkeep() { _lp=$(lwho); if [ -n "$_lp" ] && { [ -d .vid/round ] || mkdir -p .vid/round; } && printf '%s\t%s\n' "$1" "$_lp" 2>/dev/null > .vid/round/lock-proc; then :; elif [ -e .vid/round/lock-proc ]; then rm -f .vid/round/lock-proc; fi; }
    lgone() { [ -n "$LO" ] && [ "$LO" = "$LKC" ] && [ "$(printf '%s\n' "$LB" | sed -n 's/^machine: //p')" = "$(hostname)" ] || { echo away; return 0; }
      [ -n "$(pstamp $$)" ] && awk -F'\t' -v c="$LO" -v h="$(lhost)" '$1 == c && $2 == h && NF == 6 { print $3 "\t" $4; print $5 "\t" $6; f = 1 } END { exit !f }' .vid/round/lock-proc > "$W/lgp" 2>/dev/null || { echo unknown; return 0; }
      while IFS="$(printf '\t')" read -r _gp _gs; do [ "$(pstamp "$_gp")" != "$_gs" ] || { echo "runs $_gp"; return 0; }; done < "$W/lgp"; echo gone; }
    # FIX-BATCH-T2 (OW-4): GitHub never deletes a repository's default branch, and a repository whose first branch was the lock keeps
    # it as its default; refused for that, the lock is freed in place: a lock naming no session (-) at time 0, which every reader
    # reads as free (its age past VID_LOCK_COLD) and its old holder as not its own. ViD leaves the default branch as it is. lfree, the
    # delete with a lease on LO, and that in-place lock when the delete is refused for it (call-cost part 4: .vid/lock-at names it, `<commit> -`)
    lfree() { gct 'git push'; if git -C "$RP" push -q "--force-with-lease=$LR:$LO" "$SU" ":$LR" 2> "$W/lfe"; then rm -f .vid/lock-session; echo 'ViD github: the lock freed'; exit 0; fi
      grep -qi 'delete the current branch\|default branch' "$W/lfe" || return 1
      printf 'session: -\nmachine: -\nat: 0\n' > "$RP/lock"; git -C "$RP" -c core.longpaths=true add lock || gref 'the freed lock could not be written'
      C=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid git -C "$RP" commit-tree "$(git -C "$RP" write-tree)" -m 'ViD lock, freed') || gref 'the freed lock could not be written'
      gct 'git push'; git -C "$RP" push -q "--force-with-lease=$LR:$LO" "$SU" "$C:$LR" 2> "$W/lfe" || return 1; printf '%s -\n' "$C" | put .vid/lock-at || :
      rm -f .vid/lock-session; echo "ViD github: the lock freed in place (vid-state/lock is the repository's default branch, which GitHub never deletes)"; exit 0; }
    # call-cost part 4 (C5, K19): a renewal or a free of the lock this folder pushed last for this session (.vid/lock-at) is one push with
    # a lease on that commit, with no read; one the lease refuses reads the lock as below and goes on as before
    LCW=''; if [ "$CMD" = lock-free ] && [ $# -gt 0 ]; then [ "$1" = --closed ] && [ $# -eq 2 ] || usage; LCW=$(icwords "$2"); [ -n "$(printf %s "$LCW" | tr -d ' ')" ] || usage; ME=''; fi
    if [ "$CMD" != lock-take ] && [ -n "$ME" ] && [ -n "$LKC" ] && [ "$LKS" = "$ME" ]; then LO=$LKC
      case $CMD in lock-renew) if lpush "$ME"; then echo 'ViD github: the lock renewed'; exit 0; fi ;; lock-free) lfree || : ;; esac; fi
    # the lock's take right after the connect's restore reads its lock in the heads the restore read (the call's folder's heads), once
    LH=''; if [ "$CMD" = lock-take ] && [ -n "$VCF" ] && [ -s "$VCF/heads" ] && [ "$(head -n 1 "$VCF/heads")" = "$SU" ]; then sed 1d "$VCF/heads" > "$W/lh"; LH=1; fi; [ -z "$VCF" ] || rm -f "$VCF/heads"
    if [ -n "$LH" ]; then LL=$(awk -v r="$LR" '$2 == r' "$W/lh"); else LL=$(gn git ls-remote "$SU" "$LR" 2>/dev/null) || gref 'the lock could not be read'; fi; LO=$(printf '%s' "$LL" | cut -f1)
    # the lock's commit is fetched unless this folder pushed it last (.vid/lock-at) for this session or freed it in place, its age then not needed
    case $CMD in lock-take) LME=${1:-${CLAUDE_CODE_SESSION_ID:-}} ;; *) LME=$ME ;; esac   # the session taking it, named; else none
    if [ -n "$LO" ] && [ "$LO" = "$LKC" ] && { [ "$LKS" = - ] || { [ -n "$LME" ] && [ "$LKS" = "$LME" ]; }; }; then LS=$LKS; [ "$LS" != - ] || LS=''
    elif [ -n "$LO" ]; then gn git -C "$RP" fetch -q "$SU" "$LR" || gref 'the lock could not be read'; LB=$(git -C "$RP" show FETCH_HEAD:lock); LS=$(printf '%s\n' "$LB" | sed -n 's/^session: //p'); LA=$(printf '%s\n' "$LB" | sed -n 's/^at: //p'); [ "$LS" != - ] || LS=''; fi   # OW-4: a lock freed in place names nobody
    case $CMD in
      lock-take) S=${1:-${CLAUDE_CODE_SESSION_ID:-session-$$-$(date +%s)}}; A=$(($(date +%s) - LA)); CO=${VID_LOCK_COLD:-900}; ! _mn=$(mvd "$LS") || gref "$(mvsay "$_mn")"; if [ -n "$LO" ] && [ "$LS" != "$S" ] && [ "$A" -lt "$CO" ]; then _lg=$(lgone); _lm="the lock is held by $LS, ${A}s old; it may be taken in $((CO - A))s"
          case $_lg in gone) echo 'ViD github: the conversation that held the lock has ended on this computer' ;; runs*) gref "its conversation still runs on this computer (process ${_lg#* }): $_lm" ;;
            unknown) gref "whether its conversation still runs on this computer is not known; the owner's word that they closed it opens it now (lock-free --closed \"<their words>\"): $_lm" ;; *) gref "$_lm" ;; esac; fi
        # GM-4 proof D2: GitHub makes the first branch pushed to an empty repository its default, and never deletes its default
        # branch; so on the repository that holds the lock (FB-1 B4: state-repo:, or else the spec repository) while it holds no
        # branch yet, a main is pushed first, one commit of no files whose message does not open "ViD export of " (ownp reads no
        # export in it; the first export fast-forwards it), and the lock is never its default branch
        if [ -z "$LO" ]; then [ -n "$LH" ] || gn git ls-remote --heads "$SU" > "$W/lh" 2> "$W/lhe" || gref "the branches of $ST could not be read: $(ghwhy "$W/lhe")"
          [ -s "$W/lh" ] || emain; fi
        lpush "$S" || gref 'another session took the lock'; echo "$S" > "$W/ls" || exit 1; put .vid/lock-session < "$W/ls" || exit 1; ev "lock-taken session=$S from=${LS:-none}"; echo "ViD github: the lock is $S's" ;;
      lock-renew) lost() { echo "ViD github: refused — the lock is lost: $1" >&2; exit 3; }; [ -n "$ME" ] && [ "$LS" = "$ME" ] || lost "it is ${LS:-nobody}'s"; lpush "$ME" || { LL=$(gn git ls-remote "$SU" "$LR" 2>/dev/null) || gref 'the lock could not be renewed'; [ "$(printf '%s' "$LL" | cut -f1)" != "$LO" ] || gref 'the lock could not be renewed'; [ -n "$LL" ] || lost 'another session took it'
        # FB-7 B2: a newer lease of this same session's is no loss
        gn git -C "$RP" fetch -q "$SU" "$LR" || gref 'the lock could not be read'; [ "$(git -C "$RP" show FETCH_HEAD:lock | sed -n 's/^session: //p')" = "$ME" ] || lost 'another session took it'; }; echo 'ViD github: the lock renewed' ;;   # exit 3 only for a loss seen; a failed call is an error like any other (R4)
      lock-free) if [ -n "$LCW" ]; then [ -n "$LS" ] || { echo 'ViD github: nobody holds the lock'; exit 0; }; _lg=$(lgone)
          case $_lg in runs*) gref "the conversation that holds the lock, $LS, still runs on this computer (process ${_lg#* }): it is not closed" ;; away) gref "the lock is $LS's, not taken from this folder on this computer: the word that it is closed does not open it" ;; esac
          twlog "lock-closed session=$LS words=\"$LCW\" at=$(now)"; lfree || gref "the lock could not be freed: GitHub said: $(ghwhy "$W/lfe")"; fi
        [ -n "$ME" ] && [ "$LS" = "$ME" ] || gref "the lock is ${LS:-nobody}'s, not this session's"
        lfree || gref "the lock could not be freed: GitHub said: $(ghwhy "$W/lfe")" ;;
    esac; exit 0 ;;

  comment)
    ! ownask "${1:-}" || exit 0   # FB-3 A1.6: ViD's own ask has no issue: nothing is sent
    planner; n=${1:-}; [ "${2:-}" = --body-file ] && [ -r "${3:-}" ] && [ ! -d "$3" ] || usage
    # R12-l: read here first, for gh under its time limit has no standard input, so /dev/stdin would post nothing and say nothing
    cat "$3" > "$W/cbody" && grep -q '[^[:space:]]' "$W/cbody" || gref "$3 holds no words: nothing posted on #$n"
    ghc issue comment "$n" -R "$REPO" --body-file "$W/cbody" > /dev/null || gref "the comment on #$n could not be posted"
    tl=$(mapline ticket number "$n"); [ -n "$tl" ] && ev "ticket issue=$n step=$(kv "$tl" step) kind=$(kv "$tl" kind) state=commented"
    echo "ViD github: commented on #$n"; exit 0 ;;

  registry-sync)   # PD §2.2, §2.4, §2.6 (PARALLEL-DEVAGENTS): in GitHub auto with a registry, under the round's lock (round.sh step and next run it
    # first). The registry issue, made once the code repository exists (title `ViD: the DevAgent registry`, label <prefix>registry, logged
    # `registry <n> at=<UTC>`, never published, never closed; one the read shows by its label is taken, never a second made); its comments
    # read whole (one GET, --paginate, each one's first line); each name's state into .vid/round/devagents, `<token> TAB <state> TAB <name>`:
    # live (registered, declared after its token's newest `vid: retired`), waiting (registered, not so declared), retiring (dropped, no
    # `vid: retired` after its newest declaration), retired, unknown (declared, neither registered nor dropped); routing recorded once, at the
    # stage holder's first declaration, `routing stage=<token> before=<n> at=<UTC>` (<n> the highest issue ViD published or asked before it,
    # 0 for none); the body, its manifests, rewritten only when it differs from the last written (.vid/tw/registry-body). Prints
    # `registry #<n> made` and `routing <token> before #<n>`, each once; nothing in GitHub manual, with no registry, or with no code repository
    [ $# -eq 0 ] || usage; RF=.vid/round/devagents; manual && exit 0; devagents > "$W/da"; [ -s "$W/da" ] || { rm -f "$RF"; exit 0; }
    tw; mkdir -p .vid/round
    grep -q "^$REPO " .vid/round/code-url 2>/dev/null || rurl "$REPO" > /dev/null 2>&1 || { rm -f "$RF"; exit 0; }
    RN=$(sed -n 's/^registry \([0-9][0-9]*\) .*/\1/p' .vid/tw/log 2>/dev/null | tail -n 1)
    [ -n "$RN" ] || { RN=$(awk -F'\t' -v l="${PFX}registry" '$1 == "issue" && index("," $3 ",", "," l ",") { print $2; exit }' .vid/round/read 2>/dev/null); [ -z "$RN" ] || twlog "registry $RN at=$(now)"; }
    : > "$W/rc"; if [ -n "$RN" ]; then REGREAD=yes ghc api "repos/$REPO/issues/$RN/comments" --paginate --jq '.[] | .body | split("\n") | .[0]' > "$W/rc0" || gref "the registry issue #$RN's comments could not be read"; tr -d '\r' < "$W/rc0" > "$W/rc"; fi
    # the states: the registry's tokens, then the dropped names not registered again, then each declared token neither
    awk -F'\t' -v OFS='\t' -v DR=.vid/tw/devagents-dropped -v CF="$W/rc" 'BEGIN { while ((getline l < CF) > 0) { k++
        if (l ~ /^vid: devagent [^ |]+/) { t = substr(l, 15); sub(/[ |].*$/, "", t); DC[t] = k } else if (l ~ /^vid: retired [^ |]+/) { t = substr(l, 14); sub(/[ |].*$/, "", t); RTD[t] = k } } }
      { O[++n] = $2; NM[$2] = $1; REG[$2] = 1 }
      END { for (i = 1; i <= n; i++) { t = O[i]; print t, ((t in DC) && DC[t] > RTD[t] + 0 ? "live" : "waiting"), NM[t] }
        while ((getline l < DR) > 0) { split(l, x, "\t"); t = x[2]; if (t == "" || (t in REG) || (t in SD)) continue; SD[t] = 1; print t, ((t in RTD) && !((t in DC) && DC[t] > RTD[t]) ? "retired" : "retiring"), x[1] }
        for (t in DC) if (!(t in REG) && !(t in SD) && DC[t] > RTD[t] + 0) print t, "unknown", "-" }' "$W/da" > "$W/st"
    put "$RF" < "$W/st" || exit 1
    # PD §2.6: routing began, once, at the stage holder's first declaration
    ST=$(awk -F'\t' '$4 == 1 { print $2; exit }' "$W/da"); RL=$(grep '^routing ' .vid/tw/log 2>/dev/null | head -n 1)
    if [ -z "$RL" ] && [ -n "$ST" ] && grep -q "^$ST	live	" "$RF"; then BN=$(awk '$1 == "published" || $1 == "asked" { if ($2 ~ /^[0-9]+$/ && $2 + 0 > m) m = $2 + 0 } END { print m + 0 }' .vid/tw/log 2>/dev/null)
      twlog "routing stage=$ST before=$BN at=$(now)"; RL=$(grep '^routing ' .vid/tw/log | head -n 1); echo "routing $ST before #$BN"; fi
    # the body: a manifest a registered DevAgent, then each retiring name's, from the body last written (marked retiring, its stage taken off)
    { echo 'vid: registry'; echo "labels-prefix: $PFX" | sed 's/[[:space:]]*$//'; echo "devagent-form: $CONTRACT"
      [ -z "$RL" ] || printf 'bare-marks: %s before #%s\n' "$(kv "$RL" stage)" "$(kv "$RL" before)"
      awk -F'\t' '{ printf "devagent: %s | token: %s | engineer: %s%s | time-limit: %s | agent-time-limit: %s | agent-turn-limit: %s%s%s\n", $1, $2, $5, ($4 == 1 ? " | stage" : ""), $7, $8, $9, ($6 == "-" ? "" : " | model: " $6), ($10 == "-" ? "" : " | deploy: " $10) }' "$W/da"
      awk -F'\t' -v PB=.vid/tw/registry-body 'BEGIN { while ((getline l < PB) > 0) if (l ~ /^devagent: /) { t = l; sub(/^.*\| token: /, "", t); sub(/ .*$/, "", t); P[t] = l } }
        $2 == "retiring" { l = P[$1]; if (l == "") l = "devagent: " $3 " | token: " $1 " | engineer: - | time-limit: 604800 | agent-time-limit: 10800 | agent-turn-limit: 500"
          gsub(/ \| (stage|retiring)( \||$)/, " |", l); sub(/ \|$/, "", l); sub(/ \| time-limit: /, " | retiring | time-limit: ", l); print l }' "$RF"; } > "$W/rb"
    if [ -z "$RN" ]; then ghc label create "${PFX}registry" -R "$REPO" --force --description 'ViD: the DevAgent registry' > /dev/null || gref "the label ${PFX}registry could not be made"
      RN=$(ghc issue create -R "$REPO" --title 'ViD: the DevAgent registry' --label "${PFX}registry" --body-file "$W/rb" | sed 's|.*/||') && [ -n "$RN" ] || gref 'the registry issue could not be made'
      twlog "registry $RN at=$(now)"; put .vid/tw/registry-body < "$W/rb" || exit 1; echo "registry #$RN made"; exit 0; fi
    cmp -s "$W/rb" .vid/tw/registry-body || { ghc issue edit "$RN" -R "$REPO" --body-file "$W/rb" > /dev/null || gref "the registry issue #$RN's body could not be written"; put .vid/tw/registry-body < "$W/rb" || exit 1; }
    exit 0 ;;

  team-plan)   # FP-P1 F-45 (§14 design 3 to 5): the plan by team on the code repository's branch vid-plan, GitHub manual alone (above)
    # GitHub manual recorded too (ghmode): /vid mode's call reads under manual's rules before the mode is recorded (lib.sh manual), so a
    # switch that ends without recording it (a refusal after the lock, `need` lines) writes nothing; a switch recorded, or a re-take, writes
    [ $# -eq 0 ] || usage; manual && [ "$(ghmode)" = manual ] || exit 0
    sh "$HERE/next-page.sh" write > /dev/null 2>&1 || :   # the list made again; a write that fails leaves the copy as it was
    [ -s .vid/face/team-plan.md ] || exit 0; cp .vid/face/team-plan.md "$W/tp" || gref 'the copy .vid/face/team-plan.md could not be read'
    R=$(twkey repo); [ -n "$R" ] || gref ".vid/tw/settings names no repo: <owner>/<name>"
    # the drawn-at line (`Drawn at <time>.`) left out of the comparison, as board-sync leaves out its as-of: line
    nodrawn() { grep -v '^Drawn at ' 2>/dev/null || true; }
    TB=.vid/tw/team-plan-body; if [ -f "$TB" ] && [ "$(sed -n 1p "$TB")" = "repo: $R" ] && [ "$(sed 1d "$TB" | nodrawn)" = "$(nodrawn < "$W/tp")" ]; then exit 0; fi
    tw; TPLAN=yes; : > "$W/tpe"
    tpno() { _g=$(ghwhy "$W/tpe" | sed 's/^gh: //'); echo "team-plan unwritten — ${_g:-GitHub gave no reply}"; exit 1; }
    PH=''; if ! PH=$(ghc api "repos/$REPO/git/ref/heads/vid-plan" --jq .object.sha 2> "$W/tpe"); then grep -q 'HTTP 404' "$W/tpe" || tpno; PH=''
      else printf '%s\n' "$PH" | grep -qxE '[0-9a-f]{40}' || tpno; fi
    # the tree: TEAM-PLAN.md alone, its content inline, as a JSON string
    LC_ALL=C awk 'function esc(s,   o, i, c) { o = ""; for (i = 1; i <= length(s); i++) { c = substr(s, i, 1)
          if (c == "\\") o = o "\\\\"; else if (c == "\"") o = o "\\\""; else if (c == "\t") o = o "\\t"; else if (c in C) o = o C[c]; else o = o c }; return o }
      BEGIN { for (i = 1; i < 32; i++) if (i != 9) C[sprintf("%c", i)] = sprintf("\\u%04x", i); printf "{\"tree\":[{\"path\":\"TEAM-PLAN.md\",\"mode\":\"100644\",\"type\":\"blob\",\"content\":\"" }
      { printf "%s\\n", esc($0) } END { printf "\"}]}\n" }' "$W/tp" > "$W/pj" || gref 'the tree could not be written'
    TT=$(ghc api -X POST "repos/$REPO/git/trees" --input "$W/pj" --jq .sha 2> "$W/tpe") && [ -n "$TT" ] || tpno
    printf '{"message":"ViD: the plan by team","tree":"%s","parents":[%s],"author":{"name":"ViD","email":"vid@export.invalid"}}\n' "$TT" "${PH:+\"$PH\"}" > "$W/pj"
    TC=$(ghc api -X POST "repos/$REPO/git/commits" --input "$W/pj" --jq .sha 2> "$W/tpe") && [ -n "$TC" ] || tpno
    if [ -n "$PH" ]; then printf '{"sha":"%s","force":false}\n' "$TC" > "$W/pj"; ghc api -X PATCH "repos/$REPO/git/refs/heads/vid-plan" --input "$W/pj" --jq .ref > /dev/null 2> "$W/tpe" || tpno
      L="team-plan written $(printf %.12s "$TC")"
    else printf '{"ref":"refs/heads/vid-plan","sha":"%s"}\n' "$TC" > "$W/pj"; ghc api -X POST "repos/$REPO/git/refs" --input "$W/pj" --jq .ref > /dev/null 2> "$W/tpe" || tpno
      L="team-plan made $(printf %.12s "$TC") https://github.com/$REPO/blob/vid-plan/TEAM-PLAN.md"; fi
    { printf 'repo: %s\n' "$REPO"; cat "$W/tp"; } | put "$TB" || gref 'the body written could not be kept'; echo "$L"; exit 0 ;;
  board-sync)   # EW-4.7 (ENGINEERS-WATCH): the watch board, one issue of the code repository labelled <prefix>watch, made once and kept, only while
    # .vid/tw/settings holds a watcher: line: its body next-page.sh board's, rewritten (issue edit --body-file) only when it changed, judged without
    # its as-of: line, never closed. Its number and the body last written kept in .vid/round/board and board-body, so a call with nothing changed
    # reads nothing more; with no number on record, the board is found by the watch read's GET. Prints `board #<n> made` or `board #<n> edited`
    tw; grep -q '^watcher:' .vid/tw/settings 2>/dev/null || exit 0; mkdir -p .vid/round
    sh "$HERE/next-page.sh" board > "$W/bb" 2> "$W/e" || gref "the board could not be written: $(tail -n 1 "$W/e")"
    B=$(cat .vid/round/board 2>/dev/null || true); noas() { grep -v '^as-of: ' "$1" 2>/dev/null || true; }
    if [ -z "$B" ]; then WATCHREAD=yes; BQ='.[] | select(.pull_request == null) | select(((.body // "") | split("\n") | .[0] | rtrimstr("\r")) == "vid: watch board") | .number'
      ghc api "repos/$REPO/issues?labels=$(wenc)&state=open&per_page=100" --paginate --jq "$BQ" > "$W/bn" 2> "$W/e" || gref "the watch issues could not be read: $(tail -n 1 "$W/e")"; WATCHREAD=''; B=$(sort -n "$W/bn" | head -n 1); fi
    if [ -z "$B" ]; then ghc label create "${PFX}watch" -R "$REPO" --force > /dev/null 2>&1 || :
      U=$(ghc issue create -R "$REPO" --title 'ViD: the watch board' --body-file "$W/bb" --label "${PFX}watch") || gref 'the board could not be made'; B=${U##*/}
      echo "$B" | put .vid/round/board; put .vid/round/board-body < "$W/bb"; echo "board #$B made"; exit 0; fi
    echo "$B" | put .vid/round/board; [ "$(noas "$W/bb")" != "$(noas .vid/round/board-body)" ] || exit 0
    ghc issue edit "$B" -R "$REPO" --body-file "$W/bb" > /dev/null || gref "the board #$B could not be edited"; put .vid/round/board-body < "$W/bb"; echo "board #$B edited"; exit 0 ;;
  contract-sync)   # the number of the contract with the dev side, at each call's start (connect.sh start, under its lock): when the newest `contract <n>
    # <mode> at=` line of .vid/tw/log, for the mode the project is in, says this ViD's number (lib.sh CONTRACT), nothing. Else, in GitHub auto with an
    # issue of ViD's on record, the five labels on its work made again, each description saying the number (lword), `contract <n> on the work
    # labels`; one that fails is a refusal and no line is logged, so the next call makes them all again; with none posted, no label: each says it when
    # it is first made. In GitHub manual no label is written; after an older number the page for the team is to be handed over again (not
    # where the team's own rules are on record: the page is not handed then). Then the line is logged
    [ $# -eq 0 ] || usage; [ -f .vid/RUN-STATE.md ] || gref "contract-sync runs in ViD's repository (no .vid/RUN-STATE.md here)"
    CM=auto; ! manual || CM=manual; ! contractat "$CM" || exit 0
    if [ "$CM" = auto ]; then
      if grep -qE '^(published|asked|registry) ' .vid/tw/log 2>/dev/null; then tw
        for _lk in ticket run grade deploy board; do ghc label create "$PFX$_lk" -R "$REPO" --force --description "$(lword "$_lk")" > /dev/null || gref "the label $PFX$_lk could not say contract $CONTRACT: the next call tries again"; done
        echo "contract $CONTRACT on the work labels"; fi
    elif [ -n "$CTAT" ] && [ "$CTAT" -lt "$CONTRACT" ] && [ -z "$(skey team-rules)" ]; then echo 'the page for the team changed: hand it over again (sh checks/results.sh team --hand)'; fi
    twlog "contract $CONTRACT $CM at=$(now)"; exit 0 ;;
  holder-label)   # PD §2.3: holder-label <token>, the holder label <prefix>dev-<token> made by ghc's label create --force; round.sh's label pass, once a token
    [ $# -eq 1 ] && [ -n "$1" ] || usage; tw; ghc label create "${PFX}dev-$1" -R "$REPO" --force --description 'ViD: the DevAgent that holds it' > /dev/null || gref "the label ${PFX}dev-$1 could not be made"; exit 0 ;;

  tell-post)   # the DevAgent communication design §3.5, checks/tell.sh's post alone: tell-post <issue> <file>: the issue read once (a closed one and a
    # pull request refused, nothing posted), the comment, then the issue's comments read back for its first line. Prints `back|unread TAB <the
    # comment's address> TAB <the issue's labels>`; exit 3 when the post itself failed, so whether GitHub took it is not known
    [ $# -eq 2 ] && [ -f "$2" ] || usage; N=$1; case $N in ''|*[!0-9]*) usage ;; esac; tw
    ghc api "repos/$REPO/issues/$N" --jq '[.state, (if .pull_request then "pull" else "issue" end), ([.labels[].name] | join(","))] | @tsv' > "$W/tis" 2> "$W/e" || gref "#$N could not be read, nothing posted: $(ghwhy "$W/e")"
    IFS='	' read -r _st _kd _lb < "$W/tis"; [ "$_kd" != pull ] || gref "#$N is a pull request: a message goes on its ticket"
    [ "$_st" = open ] || gref "#$N is closed: nothing posted"
    U=$(ghc issue comment "$N" -R "$REPO" --body-file "$2" 2> "$W/e" | tail -n 1) && [ -n "$U" ] || { echo "ViD github: the message on #$N could not be posted: $(ghwhy "$W/e")" >&2; exit 3; }
    _hl=$(head -n 1 "$2"); _bu=$(ghc issue view "$N" -R "$REPO" --json comments --jq '.comments[] | .url + "\t" + (.body | split("\n") | .[0])' 2> /dev/null | tr -d '\r' | HL=$_hl awk -F'\t' '$2 == ENVIRON["HL"] { u = $1 } END { print u }') || _bu=''
    if [ -n "$_bu" ]; then printf 'back\t%s\t%s\n' "$_bu" "$_lb"; else printf 'unread\t%s\t%s\n' "$U" "$_lb"; fi; exit 0 ;;
  board-open)   # the same design §3.7: board-open <token|->: a DevAgent's board, the issue ViD's messages to it go on when they have no other, its
    # number printed: the one the read shows by its labels taken, else made, labelled <prefix>board and the DevAgent's holder label (`-`, the one
    # unnamed DevAgent: none), its `holder` line as an ask's (askheld). checks/tell.sh keeps it in .vid/tell/boards
    [ $# -eq 1 ] && [ -n "$1" ] || usage; ! manual || gref 'no board is made in GitHub manual'; tw; HTK=$1; [ "$HTK" != - ] || HTK=''; _nm=$(devagents | awk -F'\t' -v t="$HTK" '$2 == t { print $1; exit }')
    BN=$(awk -F'\t' -v b="${PFX}board" -v h="${HTK:+${PFX}dev-$HTK}" '$1 == "issue" && index("," $3 ",", "," b ",") && (h == "" || index("," $3 ",", "," h ",")) { print $2; exit }' .vid/round/read 2>/dev/null)
    [ -z "$BN" ] || { echo "$BN"; exit 0; }
    [ -z "$HTK" ] || { mkdir -p .vid/decide; touch .vid/decide/holder-labels; holdlab; }
    ghc label create "${PFX}board" -R "$REPO" --force --description "$(lword board)" > /dev/null || gref "the label ${PFX}board could not be made"
    echo "ViD posts here what it has to say to ${_nm:-the DevAgent of this repository} that belongs on no other issue, and the replies go here too. It holds no work of its own, and ViD closes it when that DevAgent retires." > "$W/bb"
    BN=$(ghc issue create -R "$REPO" --title "ViD's messages${_nm:+ to $_nm}" --body-file "$W/bb" --label "${PFX}board${HTK:+,${PFX}dev-$HTK}" | num_of_url) && [ -n "$BN" ] || gref 'the board could not be made'
    askheld "$BN"; echo "$BN"; exit 0 ;;
  board-close)   # §3.7: board-close <token>: the board of a DevAgent that retired, closed with one comment
    [ $# -eq 1 ] || usage; BN=$(awk -v t="$1" '$1 == t { n = $2 } END { print n }' .vid/tell/boards 2>/dev/null); [ -n "$BN" ] || gref "no board of $1 on record"; tw
    printf 'RM: this DevAgent is retired, so its board is closed.\nby: RM\n' > "$W/bc"; ghc issue close "$BN" -R "$REPO" > /dev/null || gref "#$BN could not be closed"
    ghc issue comment "$BN" -R "$REPO" --body-file "$W/bc" > /dev/null || echo "ViD github: #$BN is closed, its comment not posted" >&2; echo "board #$BN closed"; exit 0 ;;

  label)
    # FB-5 B1.1: on ViD's side --remove blocked takes off each label the call's read shows on it that says a question stops it (lib.sh blkl), the
    # prefix's own with none there
    BS=''; if [ -f .vid/RUN-STATE.md ]; then planner; [ ! -f .vid/round/read ] || BS=$(blkl "$(awk -F'\t' -v n="${1:-}" '$1 == "issue" && $2 == n { print $3; exit } $1 == "open" && $2 == n { print $6; exit }' .vid/round/read)" "$PFX"); else devagent; devagent_repo; PFX=$(cat "$(GD)/vid/labels-prefix" 2>/dev/null); fi
    n=${1:-}; [ -n "$n" ] || usage; shift; set -- "$@"; A=''; R=''
    while [ $# -gt 0 ]; do case "$1" in --add) A="$A${A:+,}$PFX${2:-}"; shift 2 ;; --remove) if [ "${2:-}" = blocked ] && [ -n "$BS" ]; then R="$R${R:+,}$BS"; else R="$R${R:+,}$PFX${2:-}"; fi; shift 2 ;; *) usage ;; esac; done
    [ -n "$A$R" ] || usage
    if [ -n "$A" ] && [ -n "$R" ]; then ghc issue edit "$n" -R "$REPO" --add-label "$A" --remove-label "$R" > /dev/null
    elif [ -n "$A" ]; then ghc issue edit "$n" -R "$REPO" --add-label "$A" > /dev/null; else ghc issue edit "$n" -R "$REPO" --remove-label "$R" > /dev/null; fi || gref "the labels of #$n could not be changed"
    echo "ViD github: #$n labels${A:+ +$A}${R:+ -$R}"; exit 0 ;;

  close)
    ! ownask "${1:-}" || exit 0   # FB-3 A1.6
    planner
    if [ "${1:-}" = --milestone ]; then
      S=${2:-}; [ "${3:-}" = --commit ] && C=${4:-} || usage
      ml=$(mapline milestone stage "$S"); [ -n "$ml" ] || gref "stage $S has no milestone"
      mn=$(kv "$ml" number)
      if [ -f STAGES.md ]; then awk -v k="$S" 'on && /^## / { exit } $0 ~ "^## Stage " k "( |$)" { on = 1 } on' STAGES.md | sed '/^<!--/,/-->$/d' > "$W/card"; else printf 'One stage.\n' > "$W/card"; fi
      printf '\nDone: the dev team'"'"'s CI passed every row of this stage at %s, and every row is graded KEPT. That commit is your deploy'"'"'s input.\n' "$C" >> "$W/card"
      ghc api -X PATCH "repos/$REPO/milestones/$mn" -f "description=$(cat "$W/card")" -f state=closed > /dev/null || gref "milestone $mn could not be closed"
      ev "milestone stage=$S number=$mn state=closed commit=$C"; echo "ViD github: milestone $mn (stage $S) closed at $C"; exit 0
    fi
    n=${1:-}; [ -n "$n" ] || usage; ghc issue close "$n" -R "$REPO" > /dev/null || gref "#$n could not be closed"
    echo "ViD github: #$n closed"; exit 0 ;;

  share-login)   # 0.26.10.28.7 (R6): the login, or the words that no login means a file alone
    ghauth "$W/auth" || { sed 's/^/    /' "$W/auth" >&2; echo 'ViD share: no GitHub login, the login check fails: the bundle stays a file you can send by hand' >&2; exit 1; }
    SHARE=yes; LOGIN=$(ghc api user --jq .login 2>/dev/null) && lform "$LOGIN" || gref 'your GitHub login could not be read'; echo "$LOGIN"; exit 0 ;;

  share-create)   # 0.26.10.28.7 (R6): share-create --repo <owner>/<name>, made private, in the login's account or an organisation it owns
    slogin; [ "${1:-}" = --repo ] || usage; srepo "${2:-}"
    [ "$(lc "$SOWN")" = "$(lc "$LOGIN")" ] || orgown
    if ghc repo view "$SREPO" --json name > /dev/null 2>&1; then sowned; echo "ViD share: $SREPO is there, private and yours: the share goes in it"; exit 0; fi
    SCREATE=yes ghc repo create "$SREPO" --private > /dev/null || gref "$SREPO could not be made"
    sowned; echo "ViD share: $SREPO made, private"; exit 0 ;;

  share-push)   # 0.26.10.28.7 (R6): share-push --repo <r> --project <p> --run <n> <folder>
    auth; R=''; P=''; N=''
    while [ $# -gt 1 ]; do case "$1" in --repo) R=$2 ;; --project) P=$2 ;; --run) N=$2 ;; *) break ;; esac; shift 2; done
    F=${1:-}; [ -n "$R" ] && [ -n "$P" ] && [ -n "$N" ] && [ -d "$F" ] && [ $# -eq 1 ] || usage; sname project "$P"; sname run "$N"
    # the scan first, on the folder as it is now: a bundle changed after its scan is never pushed, and nothing is called
    # nothing but files and folders: a link's own text is no file any scan reads
    [ -z "$(find "$F" ! -type f ! -type d | head -n 1)" ] || gref "$F holds a link or another special file ($(find "$F" ! -type f ! -type d | head -n 1 | sed "s|^$F/||")): nothing is pushed"
    sh "$HERE/share.sh" scan "$F" > "$W/scan" 2>&1 || { sed 's/^/    /' "$W/scan" >&2; gref "the bundle's scan finds something left in $F: nothing is pushed"; }
    F=$(cd "$F" && pwd -P); srepo "$R"; SHARE=yes; LOGIN=$(ghc api user --jq .login 2>/dev/null) && lform "$LOGIN" || gref 'your GitHub login could not be read'
    sowned; U=$(ghc repo view "$SREPO" --json url --jq .url 2>/dev/null) && [ -n "$U" ] || gref "no access to $SREPO"
    B=$W/share.git; git init -q --bare "$B" || gref 'a temporary repository could not be made'; mkdir "$W/nohooks"
    # G [<index>] <git args>: git on the temporary repository, no hook, no line-ending change; an index file given is the one used,
    # with GW the work tree (an empty folder unless the bundle's is set), never the project's
    mkdir "$W/wt"; GW=$W/wt
    G() { case "$1" in "$W"/i*) _gi=$1; shift; GIT_INDEX_FILE=$_gi GIT_WORK_TREE=$GW git -c core.bare=false -c core.longpaths=true -c core.hooksPath="$W/nohooks" -c core.autocrlf=false -c core.safecrlf=false --git-dir="$B" "$@" ;;
      *) git -c core.longpaths=true -c core.hooksPath="$W/nohooks" -c core.autocrlf=false -c core.safecrlf=false --git-dir="$B" "$@" ;; esac; }
    M=$(gn G ls-remote "$U" refs/heads/main 2>/dev/null | cut -f1)
    # FIX-BATCH-T1 (B-8): a share repository holds shares alone — empty is no branch at all; with a main, every file is a
    # top-level README.md or lies in a run folder projects/<p>/<n>/ that holds its MANIFEST.json; else nothing is written
    if [ -z "$M" ]; then _hd=$(gn G ls-remote --heads "$U" 2>/dev/null) || gref "the branches of $SREPO could not be read: nothing is pushed"
      _ob=$(printf '%s\n' "$_hd" | sed -n '1s#.*refs/heads/##p')
      [ -z "$_ob" ] || gref "$SREPO has branches but no main (its branch $_ob): a share goes to a repository of its own; make one with share-create"; fi
    if [ -n "$M" ]; then gn G fetch -q "$U" "+refs/heads/main:refs/heads/main" 2>/dev/null || gref "$SREPO could not be fetched"
      G ls-tree -rz --name-only refs/heads/main > "$W/tree" || gref "$SREPO's main could not be read: nothing is pushed"
      _op=$(tr '\0' '\n' < "$W/tree" | awk '{ L[NR] = $0 } $0 ~ /^projects\/[^\/]+\/[^\/]+\/MANIFEST\.json$/ { R[substr($0, 1, length($0) - 13)] = 1 }
        END { for (i = 1; i <= NR; i++) { f = L[i]; if (f == "") { print "a file name holding a line break"; exit } if (f == "README.md") continue
          split(f, a, "/"); k = a[1] "/" a[2] "/" a[3] "/"; if (a[1] == "projects" && (k in R)) continue; print f; exit } }')
      [ -z "$_op" ] || gref "$SREPO holds more than shares ($_op): a share goes to a repository of its own; make one with share-create"
      ! G cat-file -e "$M:projects/$P/$N" 2>/dev/null || gref "projects/$P/$N is in $SREPO already: a run's folder is never overwritten; pick another run name"; fi
    GW=$F; G "$W/i1" add -A -f . || gref "the bundle's files could not be read"; GW=$W/wt
    T1=$(G "$W/i1" write-tree) || gref 'the bundle tree could not be written'
    if [ -n "$M" ]; then G "$W/i2" read-tree "$M"; else G "$W/i2" read-tree --empty; fi || gref 'the main tree could not be read'
    G "$W/i2" read-tree --prefix="projects/$P/$N/" "$T1" && T=$(G "$W/i2" write-tree) || gref 'the share tree could not be written'
    set -- -m "ViD share: projects/$P/$N"; [ -z "$M" ] || set -- -p "$M" "$@"
    # authored and committed as ViD <vid@export.invalid>, in the call's own environment, as spec-export's: no one's name or address
    C=$(GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid \
      git -c core.longpaths=true -c core.hooksPath="$W/nohooks" --git-dir="$B" commit-tree "$T" "$@") || gref 'the share commit could not be made'
    sowned   # private and owned again, right before the push
    gct 'git push'; G push -q "$U" "$C:refs/heads/main" 2> "$W/push" || { sed 's/^/    /' "$W/push" >&2; gref "the share could not be pushed to $SREPO (a fast-forward of main only)"; }
    echo "ViD share: projects/$P/$N pushed to $SREPO as $(printf '%.12s' "$C")"; exit 0 ;;

  share-invite)   # 0.26.10.28.7 (R6): share-invite --repo <r> --who <login> --shown-write-words --second-yes
    auth; R=''; WHO=''; SW=''; SY=''
    while [ $# -gt 0 ]; do case "$1" in --repo) R=${2:-}; shift ;; --who) WHO=${2:-}; shift ;; --shown-write-words) SW=yes ;; --second-yes) SY=yes ;; *) usage ;; esac; shift; done
    [ -n "$R" ] && [ -n "$WHO" ] || usage
    [ "$SW" = yes ] && [ "$SY" = yes ] || gref 'an invitation needs --shown-write-words and --second-yes: the write-access words shown, then a yes to invite; nothing is invited'
    lform "$WHO" || gref "'$WHO' is not a GitHub login: nothing is invited"; srepo "$R"
    SHARE=yes; LOGIN=$(ghc api user --jq .login 2>/dev/null) && lform "$LOGIN" || gref 'your GitHub login could not be read'
    sowned; [ "$(printf '%s' "$WHO" | tr 'A-Z' 'a-z')" != "$(printf '%s' "$LOGIN" | tr 'A-Z' 'a-z')" ] || gref "$WHO is you: nothing is invited"
    TY=$(ghc api "users/$WHO" --jq .type 2>/dev/null) || gref "the account $WHO could not be read: nothing is invited"
    if [ "$SORG" = no ]; then [ "$TY" = User ] || gref "On a repository in a personal account, GitHub invites people only, not an organisation: $WHO reads as $TY. Nothing is invited."
    else [ "$TY" = User ] || gref "$WHO reads as $TY: the verb invites a person; a team of $SOWN is added by hand (the repository's Settings, Collaborators and teams)"; fi
    if ghc api "repos/$SREPO/collaborators/$WHO" > /dev/null 2>&1; then echo "ViD share: $WHO has access to $SREPO already: not invited again"; exit 0; fi
    ghc api "repos/$SREPO/invitations" --paginate --jq '.[].invitee.login' > "$W/inv" 2>/dev/null || gref "the invitations of $SREPO could not be read: nothing is invited"
    if tr 'A-Z' 'a-z' < "$W/inv" | grep -qxF "$(printf '%s' "$WHO" | tr 'A-Z' 'a-z')"; then echo "ViD share: $WHO is invited to $SREPO already, pending: not invited again"; exit 0; fi
    sowned   # private and owned again, right before the invitation
    if [ "$SORG" = yes ]; then ghc api -X PUT "repos/$SREPO/collaborators/$WHO" -f permission=pull > /dev/null || gref "$WHO could not be invited"; A=read
    else ghc api -X PUT "repos/$SREPO/collaborators/$WHO" > /dev/null || gref "$WHO could not be invited"; A=write; fi
    echo "ViD share: $WHO invited to $SREPO, $A access; to take it away: the repository's Settings, then Collaborators, then Remove"; exit 0 ;;

  review-open|review-read|review-say|review-end)   # SPEC-ON-GITHUB part 2, R2 to R5: an outside team's review of the spec, for checks/spec-review.sh alone, in every mode.
    # Each takes the round <k>, a folder of .vid/tw/reviews/ whose file `round` names its repository, the newest line of a key counting; its calls go
    # through spcall, to that repository alone, and never to one this project uses for anything else (rvnot).
    # review-open <k> <owner/name>: that repository made private (mkrepo), or used: private, and with no branch or tag, or named by an earlier round here;
    #   an empty first commit on main where there is no main; the round's pages on the branch review/<k>, one commit on main; one pull request, its title
    #   and its body's first line S-10. Called again after a stop it goes on: the same branch, the same pull request. Prints its address
    # review-read <k>: every comment on GitHub, all pages: `pr <state> <head> <main>`, then for each `e <key> <kind> <id> <address> <login> <time> <state>
    #   <where> <title>` and its words, `b <line>` a line; key line-<id>, whole-<id>, review-<id> or issue-<n>. Tab-separated; it judges nothing
    # review-say <k> <key> <id> <file|-> [--close]: the file as the answer to it: a reply to the line's comment <id>, a comment on the pull request, or one on
    #   the issue; --close: the issue closed after. -: closed alone
    # review-end <k>: the round's own commit pushed to main, never forced, which ends the pull request (`pushed`); main elsewhere, as when somebody pressed
    #   Merge: nothing pushed (`moved`). The pull request closed where it is still open
    case ${1:-} in ''|*[!0-9]*) usage ;; esac; K=$1; RD=.vid/tw/reviews/$K; shift; [ -d "$RD/pages" ] || gref "no review $K here: spec-review.sh pages makes its pages"
    rvg() { sed -n "s/^$1 //p" "$RD/round" 2>/dev/null | tail -n 1; }; rvp() { printf '%s\n' "$1" >> "$RD/round" || gref "$RD/round could not be written"; }
    rvnot() { for _x in "$(codekey repo)" "$(twkey repo)" "$(twkey spec-repo)" "$(twkey state-repo)" "$(twkey spec-home)" "$(git config --get vid.copy 2>/dev/null || :)" "$HUB"; do [ -z "$_x" ] || [ "$(lc "$_x")" != "$(lc "$1")" ] || gref "$1 is a repository this project uses for something else, which reviewers must never open: name another, or a new one"; done; }
    rvpriv() { _v=$(ghc repo view "$SPC" --json visibility,url --jq '"\(.visibility) \(.url)"' 2> "$W/e") && RU=${_v#* } && [ -n "$RU" ] || gref "$SPC could not be read: $(ghwhy "$W/e")"; [ "${_v%% *}" = PRIVATE ] || gref "$SPC is not a private repository: nothing is sent"; }
    RG() { git -c core.hooksPath=/dev/null -c core.autocrlf=false --git-dir="$W/rv" "$@"; }
    # rvmake <main's commit> <time>: RH, the commit of the round's pages on it: main's files, with the pages in place of an earlier round's. The same three give the same commit
    rvmake() { RG ls-tree "$1" | grep -vE '	(README|product|stages|architecture)\.md$' > "$W/rvt1"; for _p in README.md product.md stages.md architecture.md; do
        [ ! -f "$RD/pages/$_p" ] || { _b=$(RG hash-object -w -- "$PWD/$RD/pages/$_p") && printf '100644 blob %s\t%s\n' "$_b" "$_p" >> "$W/rvt1"; } || return 1; done
      RT=$(RG mktree < "$W/rvt1") && RH=$(rvc "$2" "$RT" -p "$1" -m "The pages for review $K"); }
    rvc() { _d=$1; shift; GIT_AUTHOR_NAME=ViD GIT_AUTHOR_EMAIL=vid@export.invalid GIT_COMMITTER_NAME=ViD GIT_COMMITTER_EMAIL=vid@export.invalid GIT_AUTHOR_DATE=$_d GIT_COMMITTER_DATE=$_d RG commit-tree "$@"; }
    rvpush() { gct 'git push'; RG push -q "$@" 2> "$W/e"; }
    # rvpage <connection> <cursor or empty>: that part of the read's query, 100 a page
    rvpage() { _af=''; [ -z "$2" ] || _af=", after: \"$2\""; _cm="{ pageInfo { hasNextPage endCursor } nodes { url createdAt body author { login } } }"; case $1 in
        whole) echo "whole: comments(first: 100$_af) $_cm" ;; said) echo "said: reviews(first: 100$_af) { pageInfo { hasNextPage endCursor } nodes { url submittedAt state body author { login } } }" ;;
        lines) echo "lines: reviewThreads(first: 100$_af) { pageInfo { hasNextPage endCursor } edges { cursor node { path line originalLine comments(first: 100) { pageInfo { hasNextPage endCursor } nodes { url createdAt state body author { login } } } } } }" ;;
        issues) echo "issues: issues(first: 50$_af, orderBy: {field: CREATED_AT, direction: ASC}) { pageInfo { hasNextPage endCursor } nodes { number url title state createdAt body author { login } comments(first: 100) $_cm } }" ;; esac; }
    # RVJ: what the answer's --jq shares: every field on one line, no control character of anybody's words left, a page not the last named by `more`
    RVJ='def one: tostring | gsub("[\\t\\r\\n]+"; " ") | gsub("[\\x00-\\x1f\\x7f]"; ""); def words: (. // "") | split("\n") | .[] | gsub("\\t"; "    ") | gsub("[\\x00-\\x1f\\x7f]"; "") | "b\t" + .;
      def id: capture("(?<n>[0-9]+)$").n; def who: (.author.login // "ghost"); def e($k; $kind; $at; $st; $wh; $ti): (["e", $k, $kind, (.url | id), .url, who, $at, $st, $wh, $ti] | map(one) | join("\t")), (.body | words);
      def more($a): select(.pageInfo.hasNextPage) | (["more"] + $a + [.pageInfo.endCursor]) | join("\t"); def lk: "line-" + (.[0].url | id);'
    rvask() { printf 'query { repository(owner: "%s", name: "%s") { %s } }\n' "${SPC%%/*}" "${SPC#*/}" "$1" > "$W/rv.q"; ghc api graphql -F query=@"$W/rv.q" --jq "$RVJ .data.repository | $2" 2> "$W/e" || gref "the comments in $SPC could not be read: $(ghwhy "$W/e")"; }
    case $CMD in review-open) [ $# -eq 1 ] || usage; SPCN=$1; printf '%s\n' "$SPCN" | grep -qxE '[A-Za-z0-9-]+/[A-Za-z0-9._-]+' || gref "'$SPCN' is not <owner>/<name>" ;; *) SPCN=$(rvg repo); [ -n "$SPCN" ] && [ -n "$(rvg pr)" ] || gref "review $K is not open" ;; esac
    rvnot "$SPCN"; auth; ME=$(ghme); [ -n "$ME" ] || gref 'GitHub did not say which login is signed in'; PR=$(rvg pr)
    case $CMD in
      review-open) UN=$(rvg until); C12=$(sed -n 's/^commit //p' "$RD/made" 2>/dev/null | cut -c1-12); [ -n "$UN" ] && [ ${#C12} -eq 12 ] || usage; [ -z "$PR" ] || gref "review $K is open already, as pull request #$PR of $(rvg repo)"
        _r=0; mkrepo review "$SPCN" || _r=$?; [ "$_r" != 2 ] || gref "$SPCN exists and is not private: name a private one, or a new one"; [ "$_r" = 0 ] || gref "the repository $SPCN could not be made"
        SPC=$SPCN; rvpriv; gn git ls-remote --heads --tags --refs "$RU" > "$W/rvl" 2> "$W/e" || gref "the branches of $SPC could not be read: $(ghwhy "$W/e")"
        [ ! -s "$W/rvl" ] || cat .vid/tw/reviews/*/round 2>/dev/null | tr 'A-Z' 'a-z' | grep -qxF "repo $(lc "$SPC")" || gref "$SPC holds branches or tags that no review of this project's put there, and reviewers would read them: name a new one"
        [ "$(lc "$(rvg repo)")" = "$(lc "$SPC")" ] || rvp "repo $SPC"
        git init -q --bare "$W/rv" || gref 'a scratch repository could not be made'; AT=$(now); RB=$(awk '$2 == "refs/heads/main" { print $1 }' "$W/rvl")
        if [ -z "$RB" ]; then RB=$(rvc "$AT" "$(RG hash-object -w -t tree /dev/null)" -m "The spec's reviews") && rvpush "$RU" "$RB:refs/heads/main" || gref "the first commit of $SPC could not be pushed: $(ghwhy "$W/e")"
        else gn git --git-dir="$W/rv" fetch -q --no-tags "$RU" refs/heads/main 2> "$W/e" && RB=$(RG rev-parse FETCH_HEAD) || gref "the main of $SPC could not be read: $(ghwhy "$W/e")"; fi
        rvmake "$RB" "$AT" || gref 'the commit of the pages could not be made'; [ "$RT" != "$(RG rev-parse "$RB^{tree}")" ] || gref "the pages are as the last round left them in $SPC: there is nothing new to review"
        rvp "at $AT"; rvp "base $RB"; rvp "head $RH"; _o=$(awk -v b="refs/heads/review/$K" '$2 == b { print $1 }' "$W/rvl")
        rvpush --force-with-lease="refs/heads/review/$K:$_o" "$RU" "$RH:refs/heads/review/$K" || gref "the pages could not be pushed to $SPC: $(ghwhy "$W/e")"   # this round's own branch, no pull request of it recorded yet
        TI="vid: review $K of the spec at $C12, until $UN"
        { printf '%s\n\n' "$TI"; cat "$RD/look-at"; printf '\nStart with `README.md`: it says how to comment. Comments are taken until %s.\n' "$UN"; } > "$W/rvb"
        rvask "pullRequests(first: 1, states: [OPEN], headRefName: \"review/$K\") { nodes { number } }" '.pullRequests.nodes[].number' > "$W/rvn" || exit 1; PR=$(cat "$W/rvn")
        if [ -n "$PR" ]; then ghc pr edit "$PR" -R "$SPC" --title "$TI" --body-file "$W/rvb" > /dev/null 2> "$W/e" || gref "the pull request #$PR could not be written: $(ghwhy "$W/e")"
        else PR=$(ghc pr create -R "$SPC" --head "review/$K" --base main --title "$TI" --body-file "$W/rvb" 2> "$W/e" | num_of_url) && [ -n "$PR" ] || gref "the pull request could not be opened: $(ghwhy "$W/e"). Run it again"; fi
        rvp "login $ME"; rvp "pr $PR"; echo "https://github.com/$SPC/pull/$PR"; exit 0 ;;
      review-read) [ $# -eq 0 ] || usage; SPC=$SPCN; : > "$W/rvo"; echo "whole
said
lines
issues" > "$W/rvm"; _m1=1
        # each turn asks the next page of every part that has one, in one query; then a thread's or an issue's own later comments, one query each
        while [ -s "$W/rvm" ]; do _q=''; _i=''; while IFS='	' read -r _c _a; do if [ "$_c" = issues ]; then _i=$(rvpage issues "$_a"); else _q="$_q $(rvpage "$_c" "$_a")"; fi; done < "$W/rvm"
          [ -z "$_q" ] || _q="pr: pullRequest(number: $PR) { state headRefOid $_q }"; [ -z "$_m1" ] || _q="visibility main: ref(qualifiedName: \"refs/heads/main\") { target { oid } } $_q"
          rvask "$_q $_i" '(select(.visibility) | "v\t" + .visibility), (select(.main) | "main\t" + .main.target.oid), (.pr // empty | "pr\t" + .state + "\t" + .headRefOid,
            (.whole // empty | (.nodes[] | e("whole-" + (.url | id); "whole"; .createdAt; "-"; "-"; "-")), more(["page", "whole"])),
            (.said // empty | (.nodes[] | select(.state != "PENDING" and ((.body // "") | test("[^ \\t\\r\\n]"))) | e("review-" + (.url | id); "review"; .submittedAt; .state; "-"; "-")), more(["page", "said"])),
            (.lines // empty | (.edges as $e | range(0; $e | length) as $i | $e[$i].node as $t | [$t.comments.nodes[] | select(.state != "PENDING")] | select(length > 0) | lk as $k
              | (.[] | e($k; "line"; .createdAt; "-"; $t.path + ":" + (($t.line // $t.originalLine // 0) | tostring); "-")), ($t.comments | more(["thread", $k, (if $i > 0 then $e[$i - 1].cursor else "-" end)]))), more(["page", "lines"]))),
            (.issues // empty | (.nodes[] | . as $s | "issue-" + (.number | tostring) | . as $k | ($s | e($k; "issue"; .createdAt; .state; "-"; .title)), ($s.comments | (.nodes[] | e($k; "issue"; .createdAt; $s.state; "-"; $s.title)), more(["issue", $k, "-"]))), more(["page", "issues"]))' > "$W/rvp" || exit 1
          # a thread first on its page follows the cursor that page was asked with
          _a=$(sed -n 's/^lines	//p' "$W/rvm"); grep -v '^more	' "$W/rvp" >> "$W/rvo" || :; sed -n 's/^more	page	//p' "$W/rvp" > "$W/rvm"; awk -F'\t' -v OFS='\t' -v a="${_a:--}" '$1 == "more" && $2 != "page" { if ($2 == "thread" && $4 == "-") $4 = a; print $2, $3, $4, $5 }' "$W/rvp" >> "$W/rvt"; _m1=''; done
        while [ -s "$W/rvt" ]; do IFS='	' read -r _c _k _b _a < "$W/rvt"; sed 1d "$W/rvt" > "$W/rvt2"; mv "$W/rvt2" "$W/rvt"
          if [ "$_c" = issue ]; then rvask "x: issue(number: ${_k#issue-}) { state title $(rvpage whole "$_a") }" '.x | . as $s | .whole | (.nodes[] | e("'"$_k"'"; "issue"; .createdAt; $s.state; "-"; $s.title)), more(["issue", "'"$_k"'", "-"])' > "$W/rvp" || exit 1
          else _x=''; [ "$_b" = - ] || _x=", after: \"$_b\""; rvask "pr: pullRequest(number: $PR) { lines: reviewThreads(first: 1$_x) { nodes { path line originalLine comments(first: 100, after: \"$_a\") { pageInfo { hasNextPage endCursor } nodes { url createdAt state body author { login } } } } } }" \
            '.pr.lines.nodes[] | . as $t | .comments | (.nodes[] | select(.state != "PENDING") | e("'"$_k"'"; "line"; .createdAt; "-"; $t.path + ":" + (($t.line // $t.originalLine // 0) | tostring); "-")), more(["thread", "'"$_k"'", "'"$_b"'"])' > "$W/rvp" || exit 1; fi
          grep -v '^more	' "$W/rvp" >> "$W/rvo" || :; sed -n 's/^more	//p' "$W/rvp" >> "$W/rvt"; done
        [ "$(sed -n 's/^v	//p' "$W/rvo")" = PRIVATE ] || gref "$SPC is not a private repository any more: make it private again; nothing is read or sent"
        awk -F'\t' -v OFS='\t' '$1 == "v" { next } $1 == "main" { m = $2; next } $1 == "pr" { if (!p++) print $0, m; next } { print }' "$W/rvo"; exit 0 ;;
      review-say) { [ $# -eq 3 ] || { [ $# -eq 4 ] && [ "$4" = --close ]; }; } && { [ "$3" = - ] || [ -s "$3" ]; } || usage; case $2 in ''|*[!0-9]*) usage ;; esac; SPC=$SPCN; rvg login | grep -qxF "$ME" || rvp "login $ME"
        if [ "$3" != - ]; then LC_ALL=C awk "$MPF"'{ gsub(/[\001-\010\013-\037\177]/, ""); print unpath($0, 1) }' "$3" > "$W/rvb" || gref 'the answer could not be read'
          case $1 in line-*) LC_ALL=C awk 'BEGIN { printf "{\"body\":\"" } { gsub(/\\/, "\\\\&"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); printf "%s%s", (NR > 1 ? "\\n" : ""), $0 } END { print "\"}" }' "$W/rvb" > "$W/rvj"
              ghc api -X POST "repos/$SPC/pulls/$PR/comments/$2/replies" --input "$W/rvj" --jq .html_url > /dev/null 2> "$W/e" ;;
            whole-*|review-*) ghc pr comment "$PR" -R "$SPC" --body-file "$W/rvb" > /dev/null 2> "$W/e" ;; issue-*) ghc issue comment "$2" -R "$SPC" --body-file "$W/rvb" > /dev/null 2> "$W/e" ;; *) usage ;; esac || gref "the answer to $1 could not be posted: $(ghwhy "$W/e")"; fi
        [ "${4:-}" != --close ] || case $1 in issue-*) ghc issue close "$2" -R "$SPC" > /dev/null 2> "$W/e" || gref "the issue #$2 could not be closed: $(ghwhy "$W/e")" ;; *) usage ;; esac; exit 0 ;;
      review-end) [ $# -eq 0 ] || usage; SPC=$SPCN; rvpriv; git init -q --bare "$W/rv" || gref 'a scratch repository could not be made'; RB=$(rvg base); RW=$(rvg head)
        rvmain() { gn git ls-remote "$RU" refs/heads/main > "$W/rvl" 2> "$W/e" || gref "the main of $SPC could not be read: $(ghwhy "$W/e")"; RM=$(cut -f1 "$W/rvl"); }; rvmain; RS=moved
        if [ "$RM" = "$RB" ]; then gn git --git-dir="$W/rv" fetch -q --no-tags "$RU" refs/heads/main 2> "$W/e" || gref "the main of $SPC could not be read: $(ghwhy "$W/e")"
          rvmake "$RB" "$(rvg at)" && [ "$RH" = "$RW" ] || gref "the pages kept in $RD/pages are not the ones the reviewers read: put them back as they were"
          rvpush "$RU" "$RH:refs/heads/main" || { cp "$W/e" "$W/e1"; rvmain; [ "$RM" != "$RB" ] || gref "the pages could not be pushed to the main of $SPC: $(ghwhy "$W/e1")"; }; [ "$RM" != "$RB" ] || RM=$RW; fi
        [ "$RM" != "$RW" ] || RS=pushed
        # GitHub ends the pull request a moment after its commit is on main; one still open then is closed
        _n=0; while :; do _s=$(ghc pr view "$PR" -R "$SPC" --json state --jq .state 2> "$W/e") || gref "the pull request #$PR could not be read: $(ghwhy "$W/e")"; [ "$_s" = OPEN ] && [ "$RS" = pushed ] && [ "$_n" -lt 2 ] || break; _n=$((_n + 1)); sleep "${VID_NET_WAIT:-5}"; done
        [ "$_s" != OPEN ] || ghc pr close "$PR" -R "$SPC" > /dev/null 2> "$W/e" || gref "the pull request #$PR could not be closed: $(ghwhy "$W/e")"; echo "$RS"; exit 0 ;;
    esac ;;

  eco-propose)   # ECOSYSTEM EC-6.1, EC-6.3: a hub change proposed — a new hub branch by git data calls, one pull request, impact's result its first comment
    BRK=''; [ "${1:-}" != --breaks ] || { BRK=$(printf '%s' "${2:-}" | tr '\t\r\n' '   '); [ -n "$BRK" ] || usage; shift 2; }
    [ $# -eq 2 ] && [ -n "$2" ] || usage; CF=$1; WD=$(printf '%s' "$2" | tr '\t\r\n' '   ')
    [ -n "$HUB" ] || gref "no hub is named: the vid-ecosystem block's ecosystem: (ARCHITECTURE.md), or .vid/ecosystem's hub:"
    [ -d "$CF" ] || gref "no candidate folder $CF"
    # EC-6.4, §12: develop proposes by the hand form alone
    [ "$(sed -n 's/^mode:[[:space:]]*//p' .vid/RUN-STATE.md 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')" = tickets ] ||
      gref "in develop ViD writes nothing to the hub: the hand form, sh checks/ecosystem.sh lay <candidate folder> <dir>, lays the files and the page out, and a person opens the pull request (EC-6.4)"
    ES=$(tr -d '\r' < ARCHITECTURE.md 2>/dev/null | sed -n '/^```vid-ecosystem[[:space:]]*$/,/^```[[:space:]]*$/p' | sed -n 's/^[[:space:]]*system:[[:space:]]*//p' | head -n 1 | sed 's/[[:space:]]*$//'); ES=${ES:-ecosystem}
    printf '%s\n' "$ES" | grep -qE '^[A-Za-z0-9][A-Za-z0-9_-]*$' || gref "the block's system: '$ES' is not a name a branch takes"
    auth
    # the hub's main as it is now, into .vid/hub.git; the candidate is checked and its impact read against it
    sh "$0" hub-fetch > /dev/null 2> "$W/e" || gref "the hub could not be fetched into .vid/hub.git: $(sed 's/^ViD github: refused — //' "$W/e" | head -n 1) — nothing opened"
    HG() { git --git-dir=.vid/hub.git "$@"; }
    M=$(HG rev-parse -q --verify 'refs/hub/main^{commit}') || gref "the hub's main is not in .vid/hub.git — nothing opened"; M12=$(printf '%s' "$M" | cut -c1-12)
    CK=0; sh "$HERE/ecosystem.sh" check "$CF" > "$W/ck" 2>&1 || CK=1
    sh "$HERE/ecosystem.sh" impact "$CF" > "$W/imp" 2> "$W/e" || gref "$(sed 's/^ViD ecosystem: refused — //' "$W/e" | head -n 1) — nothing opened"
    grep -q '^file ' "$W/imp" || gref "the candidate changes nothing on the hub's main ($M12): nothing to propose"
    # EC-6.1: a hard break (impact's flag of EC-5.2's), or a judged break, opens nothing without the owner's words naming it: each
    # version by `<id> v<n>`, a line that does not parse by its path, a judged break by the system that judged it
    awk '/^hard-break / { s = substr($0, 12); i = index(s, " — "); if (i) s = substr(s, 1, i - 1); sub(/:[0-9]+$/, "", s); print s }' "$W/imp" | sort -u > "$W/hb"
    # a row not in force opens nothing whatever the words; every other refusal of check only beside a hard break the words name
    [ "$CK" = 0 ] || { [ -s "$W/hb" ] && ! grep -q '^row ' "$W/ck"; } || gref "ecosystem.sh check refuses the candidate: $({ grep '^row ' "$W/ck"; grep -v '^row ' "$W/ck"; } | grep . | head -n 3 | sed 's/^ViD ecosystem: refused — //' | paste -sd ';' - | sed 's/;/; /g') — nothing opened"
    : > "$W/un"; while IFS= read -r b; do printf '%s' "$WD" | grep -qF -- "$b" || echo "$b" >> "$W/un"; done < "$W/hb"
    [ -z "$BRK" ] || printf '%s' "$WD" | grep -qF -- "$ES" || echo "$ES, judged: $BRK" >> "$W/un"
    [ ! -s "$W/un" ] || gref "a break opens nothing without the owner's words naming it, and these words do not name $(paste -sd ';' "$W/un" | sed 's/;/; /g') — nothing opened"
    # the number: past every branch vid-eco/<system>-<k> on the hub and every page of this system's on its main
    HUBFETCH=yes; U=$(ghc repo view "$HUB" --json url --jq .url 2> "$W/e") && [ -n "$U" ] || gref "no access to the hub $HUB: $(ghwhy "$W/e") — nothing opened"; HUBFETCH=''
    gn git ls-remote "$U" 'refs/heads/vid-eco/*' > "$W/br" 2> "$W/e" || gref "the hub's branches could not be read: $(ghwhy "$W/e") — nothing opened"
    K=$({ sed -n "s#^[0-9a-f]*	refs/heads/vid-eco/$ES-\([0-9][0-9]*\)\$#\1#p" "$W/br"; HG ls-tree --name-only "$M" pages/ | sed -n "s#^pages/vid-eco-$ES-\([0-9][0-9]*\)\.html\$#\1#p"; } | sort -n | tail -n 1)
    K=$(( ${K:-0} + 1 )); BR=vid-eco/$ES-$K; PG=pages/vid-eco-$ES-$K.html
    sh "$HERE/ecosystem.sh" lay --n "$K" "$CF" "$W/lay" > /dev/null 2> "$W/e" || gref "the files and the page could not be laid out: $(sed 's/^ViD ecosystem: refused — //' "$W/e" | head -n 1) — nothing opened"
    (cd "$W/lay" && find . -type f) | sed 's#^\./##' | LC_ALL=C sort > "$W/lf"
    # each file a blob, what GitHub names it the file's own; one tree, main's with them, as the mirror makes it here; one commit on main
    ECOPUB=yes; egd() { ghc api -X POST "repos/$HUB/git/$1" --input "$W/pj" --jq "$2" 2> "$W/gde"; }
    rm -f "$W/hix"; GIT_INDEX_FILE=$W/hix HG read-tree "$M" || gref "the hub's main could not be read from .vid/hub.git — nothing opened"; : > "$W/ent"
    while IFS= read -r p; do b=$(HG hash-object -w -- "$W/lay/$p") || gref "$p could not be read — nothing opened"
      { printf '{"content":"'; base64 < "$W/lay/$p" | tr -d '\n\r'; printf '","encoding":"base64"}\n'; } > "$W/pj"
      r=$(egd blobs .sha) || gref "$p could not be sent: $(ghwhy "$W/gde") — no branch names what was sent; nothing opened"
      [ "$r" = "$b" ] || gref "$p could not be sent as itself (GitHub made $r, not $b) — nothing opened"
      GIT_INDEX_FILE=$W/hix HG update-index --add --cacheinfo "100644,$b,$p" || gref "$p could not be put in the tree — nothing opened"; printf '%s\t%s\n' "$p" "$b" >> "$W/ent"; done < "$W/lf"
    TE=$(GIT_INDEX_FILE=$W/hix HG write-tree) || gref 'the tree could not be made here — nothing opened'
    { printf '{"base_tree":"%s","tree":[\n' "$(HG rev-parse "$M^{tree}")"; awk -F'\t' '{ L[NR] = sprintf("{\"path\":\"%s\",\"mode\":\"100644\",\"type\":\"blob\",\"sha\":\"%s\"}", $1, $2) } END { for (i = 1; i <= NR; i++) print L[i] (i < NR ? "," : "") }' "$W/ent"; printf ']}\n'; } > "$W/pj"
    TOP=$(egd trees .sha) || gref "the tree could not be made: $(ghwhy "$W/gde") — nothing opened"
    [ "$TOP" = "$TE" ] || gref "the tree could not be made as the candidate holds it (GitHub made $TOP, not $TE) — nothing opened"
    printf '{"message":"ViD %s: a hub change, %s","tree":"%s","parents":["%s"],"author":{"name":"ViD","email":"vid@export.invalid"}}\n' "$ES" "$BR" "$TOP" "$M" > "$W/pj"
    PC=$(egd commits .sha) && [ -n "$PC" ] || gref "the commit could not be made: $(ghwhy "$W/gde") — nothing opened"
    printf '{"ref":"refs/heads/%s","sha":"%s"}\n' "$BR" "$PC" > "$W/pj"
    egd refs .ref > /dev/null || gref "the branch $BR could not be made: $(ghwhy "$W/gde") — nothing opened; the next call takes the next number"
    { printf "vid: %s proposes this hub change, from %s into main at %s. ViD pushed nothing from its machine and merges nothing here: the ecosystem owner accepts it or not (/vid:vid-ecosystem accept #<n>).\n\n" "$ES" "$BR" "$M12"
      printf "The owner's words: %s\n\n" "$WD"; [ -z "$BRK" ] || printf 'Judged by %s to break: %s\n\n' "$ES" "$BRK"
      printf "The files: %s. The page: %s. What it touches (impact) is the first comment.\n" "$(grep -v '^pages/' "$W/lf" | paste -sd ';' - | sed 's/;/, /g')" "$PG"; } > "$W/pb"
    P=$(ghc pr create --repo "$HUB" --head "$BR" --base main --title "ViD $ES: $(printf '%s' "$WD" | cut -c1-80)" --body-file "$W/pb" 2> "$W/e" | num_of_url) && [ -n "$P" ] ||
      gref "the branch $BR is made, but its pull request could not be: $(ghwhy "$W/e") — open it by hand from $BR into main, with impact's result as its first comment"
    ghc pr comment "$P" --repo "$HUB" --body-file "$W/imp" > /dev/null 2> "$W/e" || gref "pull request #$P is open, but impact's result could not be its first comment: $(ghwhy "$W/e") — post it by hand"
    ECOPUB=''; echo "ViD github: proposed on $HUB: pull request #$P from $BR (head $(printf '%s' "$PC" | cut -c1-12)), with $PG; impact's result its first comment. Nothing pushed from this machine, nothing merged."; exit 0 ;;

  hub-list|hub-fetch|hub-comments|hub-comment|hub-merge)   # ECOSYSTEM (EC-3, EC-6.3, EC-8.4): the hub's calls, each on the hub alone, in every mode
    [ -n "$HUB" ] || gref "no hub is named: the vid-ecosystem block's ecosystem: (ARCHITECTURE.md), or .vid/ecosystem's hub:"
    case $CMD in
      hub-list) case $# in 0) ;; 1) [ "$1" = --main ] || usage ;; *) usage ;; esac; auth; HUBLIST=yes
        M=$(ghc api "repos/$HUB/commits/main" --jq .sha 2> "$W/e") || gref "the hub's main could not be read: $(ghwhy "$W/e")"
        [ ${#M} -eq 40 ] && case $M in *[!0-9a-f]*) false ;; *) true ;; esac || gref "the hub's main is not a commit: '$M'"
        printf 'main\t%s\n' "$M" > "$W/hl"
        if [ $# -eq 0 ]; then ghc api "repos/$HUB/pulls?state=open&per_page=100" --paginate --jq '.[] | [.number, .head.sha, .base.sha] | @tsv' > "$W/hp" 2> "$W/e" || gref "the hub's open pull requests could not be read: $(ghwhy "$W/e")"
          tr -d '\r' < "$W/hp" | awk -F'\t' 'function hx(s) { return length(s) == 40 && s !~ /[^0-9a-f]/ } NF != 3 || $1 !~ /^[0-9]+$/ || !hx($2) || !hx($3) { bad = 1; exit } { print "pr\t" $0 } END { exit bad }' > "$W/hq" ||
            gref "the hub's open pull requests came back in a form not read: $(head -n 1 "$W/hp")"
          sort -t "$(printf '\t')" -k2,2n -u "$W/hq" >> "$W/hl"
          # call-cost part 8 (§3.4 pg, §8.2): each page past the first a line of the call's count, as GitHub serves each page as a call
          _hk=$(( ($(grep -c . "$W/hq") + 99) / 100 )); while [ "$_hk" -gt 1 ]; do gct 'gh api'; _hk=$((_hk - 1)); done; fi
        HUBLIST=''; cat "$W/hl"; exit 0 ;;
      hub-fetch) for n; do case $n in ''|*[!0-9]*) usage ;; esac; done; auth; HUBFETCH=yes
        U=$(ghc repo view "$HUB" --json url --jq .url 2> "$W/e") && [ -n "$U" ] || gref "no access to the hub $HUB: $(ghwhy "$W/e")"; HUBFETCH=''
        [ -d .vid/hub.git ] || { mkdir -p .vid && git init -q --bare .vid/hub.git; } || gref '.vid/hub.git could not be made'
        RS='+refs/heads/main:refs/hub/main'; for n; do RS="$RS
+refs/pull/$n/head:refs/hub/pr/$n"; done
        gn git --git-dir=.vid/hub.git fetch -q --no-tags "$U" $RS 2> "$W/e" || gref "the hub could not be fetched into .vid/hub.git: $(ghwhy "$W/e")"
        echo "ViD github: the hub fetched into .vid/hub.git, its main $(git --git-dir=.vid/hub.git rev-parse refs/hub/main | cut -c1-12)$([ $# -eq 0 ] || printf ' and pull request(s) %s' "$(printf '%s ' "$@" | sed 's/ $//')")"; exit 0 ;;
      hub-comments) [ $# -eq 1 ] && case $1 in ''|*[!0-9]*) false ;; *) true ;; esac || usage; auth; HUBREAD=yes
        ghc api "repos/$HUB/issues/$1/comments" --paginate --jq '.[] | ["comment", (.user.login // "-"), ((.body // "") | sub("[\r\n]+$"; "") | split("\n") | map(rtrimstr("\r")) | join(" / "))] | @tsv' > "$W/hc" 2> "$W/e" ||
          gref "the comments of the hub's #$1 could not be read: $(ghwhy "$W/e")"
        HUBREAD=''; cat "$W/hc"; exit 0 ;;
      hub-comment) [ $# -eq 3 ] && case $1 in ''|*[!0-9]*) false ;; *) true ;; esac && [ "$2" = --body-file ] && [ -f "$3" ] || usage; auth; HUBPOST=yes
        ghc pr comment "$1" --repo "$HUB" --body-file "$3" > /dev/null 2> "$W/e" || gref "the comment on the hub's #$1 could not be posted: $(ghwhy "$W/e")"
        HUBPOST=''; echo "ViD github: commented on $HUB #$1"; exit 0 ;;
      hub-merge)   # EC-8.4: accept's alone, at exactly the head named, with the owner's words accept took
        [ $# -ge 2 ] || usage; HN=$1; HH=$2; shift 2; HW=''; HA=''
        while [ $# -gt 0 ]; do case $1 in --words) [ $# -ge 2 ] || usage; HW=$2; shift 2 ;; --admin) [ -z "$HA" ] || usage; HA=--admin; shift ;; *) usage ;; esac; done
        case $HN in ''|*[!0-9]*) usage ;; esac; [ ${#HH} -eq 40 ] && case $HH in *[!0-9a-f]*) false ;; *) true ;; esac || usage
        [ -n "$(printf '%s' "$HW" | tr -d '[:space:]')" ] || gref "a merge on the hub is accept's alone, with the owner's words — sh checks/ecosystem.sh accept #$HN $(printf %.12s "$HH") \"<words>\" — nothing merged"
        auth; ECOACC=yes
        if [ -n "$HA" ]; then ghc pr merge "$HN" --repo "$HUB" --merge --match-head-commit "$HH" --admin > /dev/null 2> "$W/e"
        else ghc pr merge "$HN" --repo "$HUB" --merge --match-head-commit "$HH" > /dev/null 2> "$W/e"; fi || gref "the hub's #$HN was not merged at $(printf %.12s "$HH"): $(ghwhy "$W/e")"
        ECOACC=''; echo "ViD github: merged $HUB #$HN at $(printf %.12s "$HH")$([ -z "$HA" ] || printf ' (--admin)')"; exit 0 ;;
    esac ;;

  *) usage ;;
esac
