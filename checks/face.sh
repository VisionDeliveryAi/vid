#!/bin/sh
# Purpose: ViD's face (0.26.10.29, step 1a): the sitting and the standing,
# two work-in-progress files a panel reads; never records — PRD.md and its
# answer ledger stay the only truth (RECORDS.md, "ViD's face").
#   .vid/face/sitting.json — what ViD presents at one of the sittings its
#     table holds (the four PRD sittings: interview, pause-1, pause-2,
#     pause-3; and the twelve of stops 6 to 9), in the skill's order: sections of seven kinds (text,
#     questions, list, objections, decided, figures, alone), each item with
#     ViD's id, the acts a person may take and the answer it starts at.
#   .vid/face/standing.json — the nine stops of defining a project, which
#     is current, which are done, whose turn it is, and the wait's parts;
#     FB-3 D1: and, in ticket mode, the backlog (checks/queue.sh's), its open
#     items in order, the newest ten done and how many are; computed from disk.
# Usage:
#   sh checks/face.sh write <sitting> [<lines file>|-]   the session's lines
#       for what no script prints; prd.sh --pause (and scorecard.sh where a
#       sitting shows the scorecard) beside this script supply the rest.
#       Whole or not at all: a line it cannot read is refused by number,
#       nothing written.
#   sh checks/face.sh end <sitting>     the sitting ended (a pause at its
#       commit, the interview when its answers are taken); usability (P11):
#       its line of what was agreed is kept in .vid/face/agreed
#       (YES-ASKED) in an open init whose start has `yeses=1`, a sitting that is a yes and was never put to the owner is refused, exit 1, no steps
#   sh checks/face.sh end stages <the picked plan's folder> ["<the owner's words>"]   there: the yes covers that plan as pages.sh cuts showed it, which goes
#       into agreed in the place of the one before; with the owner's words, as the folder holds it now, also after the end. No folder: any plan shown. Else as `end stages`
#   sh checks/face.sh steps <sitting> [<part>]   (SPEC-ON-CODEX R6) the skills' own
#       text of what follows that sitting's approval, up to the next one; own:<sitting>,
#       how it is presented. At most 200 lines a call, the next part's command at the end.
#       end prints the first part itself, the first write of a sitting its own: part. No .vid/ needed
#   sh checks/face.sh draft <sitting> [<lines file>|-]   usability (P13):
#       what ViD has drafted so far, the same lines as write for any of the
#       sitting's own sections (those not given are left out), written whole
#       in a third state, drafting: no buttons, never the person's turn
#   sh checks/face.sh wait parts "<name>" "<name>" …   usability (P6): the
#       parts of the wait now starting, in order, two to eight, each at most
#       60 characters
#   sh checks/face.sh wait at <n> ["<what ViD is doing, in plain words>"]
#       part n is running; the parts before it are done
#   sh checks/face.sh wait done         clears the parts (write and end do too)
#   sh checks/face.sh wait on "<part>"  FB-3 D2, for the scripts of a long call: the part of that
#       name is running, those before it done; where no parts are named, or none of that name,
#       nothing is done or written, so a script run on its own writes nothing
#   sh checks/face.sh wait now "<what ViD is doing>"   that sentence alone; nothing where no parts are named
#   sh checks/face.sh wait stop "<what it needs>"      the running part stopped, and what the call
#       needs, kept through every on and now until the next parts or done; with no parts too
#   sh checks/face.sh waiting           usability (P9): the sitting that waits, for
#       the book: `<name><TAB><stop><TAB><title>`, then `<item id><TAB><its words>`
#       a line; nothing when none waits. A read: it writes and removes nothing (but a former `settings`, below)
#   write and end also write, in Codex alone, .vid/face/page.html, the sitting as a page, and print its path (SPEC-ON-CODEX R11);
#       in an open init the project's copy, which has no skills beside it, takes an old one away and names the plugin's calls (PA3-FIXES R5)
#   write and end also run `pages.sh for <the sitting's stop>` where pages.sh
#       is beside this script, and the standing carries the pages' index
#   sh checks/face.sh standing          recompute the standing, print it
# The lines (one a line, ` | ` before free text; blank lines are skipped):
#   section <id>             the sitting's sections the session writes
#   empty <id> | <why>       a section of those with nothing in it
#   item <id> | <words>      an item, its id ViD's own (Q1, F-03, DIM-…)
#   detail | <words>         a line under the item above
#   recommend | <words>      ViD's recommendation (a question: one choice)
#   recommend | none         ViD has no recommendation for the item above
#   choice | <words>         a question's choice, or (0.26.10.29.6, S1) an
#                            alone item's, where its section has Choose
#   value | <words>          (S1) the figure shown for an item of a figures
#                            section the session writes
#   look | <why>             (S10) ViD points to the item above, the why one
#                            of: An open finding · Shapes a rule that must
#                            never break · No recommendation; the pointed
#                            items first in their section, else refused
#   section duplicates, then `item <a>~<b>` (no words) and one
#   `recommend | Merge|Keep apart|none` under it: (S2) ViD's recommendation
#                            for a pair prd.sh --pause prints; nothing else
#                            of a script's section is the session's
#   alone                    the item above is asked on its own (below)
#   alone <OQ-id>            the same for a question of the section "What must never break", which the script writes
# pause 2 is refused while a question of the critic that prd.sh --pause lists as put off to the features is no item of `gaps`,
#   and while a question of "What must never break" is one: each is asked once.
# 0.26.10.29.6 (S2): a recommendation or none is required, the write refused
#   naming the item, on each finding of pause 1, each rewording of pause 3,
#   each near-duplicate pair (every pair prd.sh --pause prints must be named
#   in `section duplicates`), and the items of the design's gaps and lines and
#   of the test list's "Look here first"; an item asked on its own (`alone`,
#   or of an alone section) may come with none. The qualities are not held to
#   it: all but the two the skill asks about start at Needs it.
#   about | <section>/<item> a finding's item: the item it is about, drawn
#                            beside it (usability, P10)
#   says <item id> | <words> the words of a withdrawn check's clause
#   judged <quality> | <words>  a judged scorecard line, as presented
#   plain-changed <id> … | none  pause 3: items whose plain sentences are
#                            shown besides those whose statement is new since
#                            the last approval, which are listed by themselves,
#                            each with what it rests on (PA3-FIXES R2)
# For the session that writes the lines (usability, P1 to P3, P7):
#   - every item starts at ViD's recommendation. A recommendation in a list or a findings section starts with the button's own words ("Cut", "Fix it: within one day", "Answer: 30 days"), then the end, a colon, a full stop, a comma, a semicolon or a dash; after a colon, the words of a button that takes them. Where a section has a standing act (the features, the qualities, the plain sentences) an item ViD gives nothing starts there.
#   - for each of the two qualities the skill wants ruled in or out, write `recommend | Needs it`, `recommend | Doesn't need it`, or `recommend | none`.
#   - write `alone` under an item whose answer would remove or weaken a failure clause, change a setting, or give a permission (a finding at the third pause that proposes a looser bound is one): it starts unanswered and holds back the send until the person answers it.
# 0.26.10.29.6 (S1, S7): where the map, as the standing shows it (the sitting
# on disk counted), stands past a sitting's stop, write and draft write
# nothing, say so in one line and exit 0; end of a sitting not on disk, or at a
# stop the map has left (a later stop done), says so, changes nothing, exits 0.
# Not so in an open init for the design's sittings and the consolidation's
# (INIT-FIXES-5 F1, F3): a corrected drawing and the tidied requirements are
# written, wait and end at stop 8 or 9 too, and the map stays where it is.
# There `write product` is refused while the tidied requirements have had no yes
# of their own (F1).
# The former sitting `settings`, which init asks no more: a call to write, end or
# read the sitting that waits puts one still on disk away; write and end of it
# exit 0 and record no answer.
# Session words holding one of ViD's own words or an id: one notice line, the
# sitting still written.
# Only where .vid/ exists (as for events): elsewhere it writes nothing and
# says so. PRD.md is read in the repository's top level (else here).
# serves: both (0.26.10.29)
set -eu
LC_ALL=C; export LC_ALL   # bytes, so no multi-byte letter is cut or trimmed
D=$(cd "$(dirname "$0")" && pwd -P)
_t=$D/lib/tool.sh; [ ! -f "$_t" ] || . "$_t"   # which tool this is, and in Codex the conversation's name (SPEC-ON-CODEX R1)
TOP=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P)
F=$TOP/.vid/face
PRD=$TOP/PRD.md
FORMAT=2   # usability (P1): items carry the answer they start at
say() { echo "ViD face: $*" >&2; }
die() { say "refused — $*"; exit 1; }
now() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
sittings() { table | awk -F'\t' '$1 == "sitting" { s = s (s ? ", " : "") $2 } END { print s }'; }
usage() { echo "ViD face: usage — sh checks/face.sh write <$(sittings | sed 's/, /|/g')> [<lines file>|-] | draft <sitting> [<lines file>|-] | end <sitting> | end stages <folder> [<the owner's words>] | steps <sitting> [<part>] | wait parts <name>… | wait at <n> [<words>] | wait on <part> | wait now <words> | wait stop <words> | wait done | waiting | current | standing" >&2; exit 2; }

# The sittings: id, the stop it is, its title, the send button's words, the
# closing line the person's message ends with (from the panel's design),
# whether its end closes its stop (usability, P8: the four PRD sittings
# do; a stop of several sittings is done by its own marks), and its short
# phrase for when it waits (usability, P12). Then its
# sections in the skill's order (CP = skills/vid-create-prd/SKILL.md): id,
# kind, who writes it (session, or the prd.sh --pause section it is read
# from), its title, its acts (id=label, a trailing + where the act takes
# words), and its standing act (usability, P1: the act every item starts at
# when ViD gave it no recommendation of its own; - for none).
# 0.26.10.29.6 (S1): the sittings of stops 6 to 9 follow, none closing
# its stop, every section the session's (docs/specs/USABILITY-3-PAUSES.md, S1's
# table). A section may carry an eighth column, its rules joined by `;`:
#   rec            every item carries `recommend | …` or `recommend | none` (S2;
#                  an item asked on its own, and a draft, are not held to it)
#   choices=A|B    every item's choices, fixed: the session gives none of its own
#   detail=<words> a fixed line under every item (S1, the access item: O7)
#   one            one item at a writing (stages-own, product)
#   nolook         no `look` line (S10: the test list's sitting)
#   then           every item has a line `detail | Then: <what the product does>` (PA3-FIXES R1; a draft is not held to it)
#   why=<words>    what an empty section says, whatever the session gave (PA3-FIXES R1)
# An act's label ending `!` (S2): an item ViD recommends it for is asked on its
# own, since that answer removes a requirement or a test.
# 0.26.10.29.6 (S4): pauses 2 and 3 carry `changed`, filled here from git.
# INIT-PHASES R10: pause 2's `plain` holds, where the overview could be made, the critical trade-offs by feature, each
# requirement with no current choice, and how many more are on the page; its title and the closing line say so. Else as the table says.
table() {
  cat <<'EOF'
sitting	interview	2	The interview	Send answers to ViD	-	yes	Your questions are ready
section	big	alone	session	The big decisions	choose=Choose,own=In my own words+	-
section	questions	questions	session	Questions	choose=Choose,own=In my own words+,pick=You pick,skip=Skip	-
section	challenge	list	session	What the first version could ship without	cut=Cut,keep=Keep	-
sitting	pause-1	3	Agree the summary	Send to ViD	With these rulings, I approve the summary.	yes	Your summary is ready
section	thesis	text	session	The summary	-	-
section	contract	list	session	The qualities it must have	in=Needs it,out=Doesn't need it	in
section	features	list	features	The features	ok=Fine,change=Change+	ok
section	findings	objections	session	The critic's findings	fix=Fix it,overrule=Leave it+	-	rec
section	decisions	decided	decisions	Decided for you	change=Change+	-
section	withdrawn	alone	withdrawn	A check ViD's draft would remove	choose=Choose,own=In my own words+	-
sitting	pause-2	4	The features, and your questions	Send to ViD	With these rulings, I approve the plain sentences.	yes	Your features are ready
section	plain	list	plain	Each rule in plain words	ok=Agree,change=Change+	ok
section	gaps	questions	session	Questions for you	choose=Choose,own=In my own words+,pick=You pick,skip=Skip	-
section	never	questions	questions	What must never break	choose=Choose,own=In my own words+	-
section	size	figures	size	The size	-	-
section	decisions	decided	decisions	Decided for you	change=Change+	-
section	changed	decided	changed	Changed since you agreed it	change=Change+	-
section	sensitive	list	sensitive	Sensitive, resting on a ViD decision	ok=Fine,change=Change+	ok
section	duplicates	list	duplicates	Possibly one rule written twice	merge=Merge,apart=Keep apart	-	rec
section	scorecard	figures	scorecard	The scorecard	-	-
section	withdrawn	alone	withdrawn	A check ViD's draft would remove	choose=Choose,own=In my own words+	-
sitting	pause-3	5	The final wording	Approve the final wording	I approve the final wording.	yes	The final wording is ready
section	decisions	decided	decisions	Decided for you	change=Change+	-
section	changed	decided	changed	Changed since you agreed it	change=Change+	-
section	rewordings	list	session	Rewordings	accept=Accept,decline=Decline	-	rec
section	findings	objections	session	Findings left	answer=Answer+,accept=Accept	-
section	duplicates	list	duplicates	Possibly one rule written twice	merge=Merge,apart=Keep apart	-	rec
section	plain	list	plain-changed	Each changed rule in plain words	ok=Agree,change=Change+	ok
section	scorecard	figures	scorecard	The scorecard	-	-
section	withdrawn	alone	withdrawn	A check ViD's draft would remove	choose=Choose,own=In my own words+	-
sitting	technical	6	Technical hints, and where it runs	Send to ViD	-	no	Your technical questions are ready
section	hints	questions	session	Your hints on design and technology	own=In my own words+,pick=You pick,skip=Skip	-
section	where	questions	session	Where it runs	choose=Choose,own=In my own words+	-
section	access	alone	session	Asked on its own	own=In my own words+	-	detail=Name the way only. Never type a password, a key or a token here.
sitting	design-gaps	7	The design's gaps	Send to ViD	With these rulings, the design's gaps are settled.	no	The design's gaps are ready for you
section	brief-only	list	session	In the brief, not in the design	draw=Draw it,out=Leave it out!,owe=Owe it+	-	rec
section	design-only	list	session	In the design, not in the brief	adopt=Adopt it,drop=Drop it,fence=Fence it off	-	rec
section	unknown	list	session	ViD cannot tell what this is	right=ViD's guess is right,name=Name it+	-	rec
sitting	design-lines	7	Where the drawings and the requirements disagree	Send to ViD	I have ruled every line.	no	The points where the drawings and the requirements disagree are ready
section	lines	objections	session	Where the drawings and the requirements disagree	design=As drawn,prd=As the requirement says,both=Both change,not=Not a disagreement	-	rec
sitting	design-approval	7	Approve the design	Approve the design	I approve the design.	no	The design is ready for your approval
section	decides	text	session	What the design decides	-	-
section	findings	objections	session	Findings on the changes	fix=Fix it,leave=Leave it+	-
section	alone	alone	session	Asked on their own	choose=Choose,own=In my own words+	-
sitting	architecture	8	The system	Send to ViD	I approve the system.	no	The system is ready for your approval
section	choices	questions	session	The technical trade-offs	choose=Choose,own=In my own words+,pick=You pick	-	rec
section	findings	objections	session	Findings on the changes	fix=Fix it,leave=Leave it+	-
sitting	tests	8	Approve the test list	Approve the test list	I approve the test list. I have not read it line by line.	no	The test list is ready for your approval
section	counted	figures	session	The test list, counted	-	-	nolook
section	look	list	session	Look here first	keep=Keep it,remove=Remove it+!,change=Change it+	-	rec;nolook;why=ViD has listed no test that waits for a decision of yours. Where it chose for you, the kinds of failure below say so.
section	kinds	list	session	Kinds of failure ViD proposes to test for	keep=Keep it,drop=Drop it	keep	nolook;then
section	alone	alone	session	Asked on their own	choose=Choose,own=In my own words+	-	nolook
sitting	tests-review	8	The changes to the test list	Send to ViD	With these rulings, I approve the changes to the test list.	no	The changes to the test list are ready
section	findings	objections	session	Findings on the changes	fix=Fix it,leave=Leave it+	-
section	alone	alone	session	Asked on their own	choose=Choose,own=In my own words+	-
sitting	consolidation	8	What consolidation changed	Send to ViD	I approve these changes.	no	The changes to the requirements are ready
section	changes	list	session	What consolidation changed in the PRD	ok=Fine,change=Change+	ok
section	alone	alone	session	Asked on their own	choose=Choose,own=In my own words+	-
sitting	product	9	The whole product	Send to ViD	-	no	The whole product is ready for your yes
section	product	alone	session	The whole product	choose=Choose,own=What to change+	-	choices=Yes;one
sitting	stages	9	The stages	Send to ViD	With these answers, I approve the stages.	no	The stages are ready
section	cuts	figures	session	The recommended plan, counted	-	-
section	stages	text	session	Its stages, and why in this order	-	-
section	which	questions	session	Which plan	choose=Choose	-
section	open	questions	session	Product choices left open	choose=Choose,own=In my own words+	-
section	findings	objections	session	Findings on the changes the cut needs	fix=Fix it,leave=Leave it+	-
sitting	stages-own	9	A question about the stages	Send to ViD	-	no	A question about the stages is ready
section	alone	alone	session	Asked on its own	choose=Choose	-	choices=Yes|No;one
EOF
}

# The skills' own words, printed where they are needed (docs/specs/SPEC-ON-CODEX-SPEC.md, R6): a conversation that was shortened no longer
# holds the skill it read at its start, and no script can know that, so they are printed always, in both tools. A row: when (after, once
# the sitting is approved, what leads to the next one; own, at its first writing), the sitting, where (init, an init not at its end; else,
# anywhere else; any), the skill, and a heading by its first words, up to the next heading, or `*`: a skill to read whole.
stepstable() {
  awk -F'\t' '{ n = split($5, h, "|"); for (i = 1; i <= n; i++) print $1 "\t" $2 "\t" $3 "\t" $4 "\t" h[i] }' <<'EOF'
after	interview	any	vid-create-prd	### 2. |### 3. |### 4. |### 5. 
after	pause-1	any	vid-create-prd	### 6. |### 7. |### 8. 
after	pause-2	any	vid-create-prd	### 9. |### 9b. |### 10. |### 11. |### Reviews converge|### 12. 
after	pause-3	init	vid-init	## 1b. 
after	pause-3	else	vid-create-prd	## Standalone
after	technical	init	vid-init	## 2. |## 3. |## 3b. |## 4. 
after	technical	init	vid-design	*
after	technical	init	vid-test-inventory	*
after	design-gaps	any	vid-design	## 3. |## 4. 
after	design-lines	any	vid-design	## 4. 
after	design-approval	any	vid-design	## 5. 
after	design-approval	init	vid-init	## 3b. 
after	architecture	init	vid-init	## 4. 
after	architecture	init	vid-test-inventory	*
after	tests	any	vid-test-inventory	## 5. |## 8. 
after	tests	init	vid-create-prd	## Consolidation
after	tests-review	any	vid-test-inventory	## 8. 
after	tests-review	init	vid-create-prd	## Consolidation
after	consolidation	init	vid-init	## 6. |## 6b. |## 6c. 
after	consolidation	init	vid-create-prd	### Reviews converge
after	product	init	vid-init	## 7. |## 7b. 
after	product	init	vid-stage	*
after	stages	any	vid-stage	## What it writes|## The doors the cut uses
after	stages	init	vid-stage	## After init's cut
after	stages	any	vid-stage	## Hand back
after	stages	init	vid-init	## 8. 
after	stages-own	init	vid-stage	## After init's cut
after	stages-own	any	vid-stage	## Hand back
after	stages-own	init	vid-init	## 8. 
own	interview	any	vid-create-prd	### 1. 
own	pause-1	any	vid-create-prd	### 5. 
own	pause-2	any	vid-create-prd	### 8. 
own	pause-3	any	vid-create-prd	### 12. 
own	technical	any	vid-init	## 1b. 
own	design-gaps	any	vid-design	## 3. 
own	design-lines	any	vid-design	## 3. 
own	design-approval	any	vid-design	## 4. 
own	architecture	any	vid-init	## 3b. 
own	tests	any	vid-test-inventory	## 5. 
own	tests-review	any	vid-test-inventory	## 5. 
own	consolidation	any	vid-create-prd	## Consolidation
own	product	any	vid-init	## 6c. 
own	stages	any	vid-stage	## The sitting
own	stages-own	any	vid-stage	## The sitting
EOF
}
# in_init: an init is open, its start with no end after it
in_init() { awk '/^stage name=init .*state=start( |$)/ { o = 1 } /^stage name=init .*state=end( |$)/ { o = 0 } END { exit !o }' "$TOP/.vid/metrics-events" 2>/dev/null; }
# again <sitting> (INIT-FIXES-5 F1, F3): in an open init a corrected design and the tidied requirements are asked, wait and end at any later stop too
again() { case $1 in design-*|consolidation) in_init ;; stages) is_yes stages ;; *) is_yes "$1" && ! has_yes "$1" ;; esac; }
# YES-ASKED: is_yes: a sitting that is a yes, in an open init whose start has `yeses=1`; has_yes: agreed holds it; late_yes: again, but a pause between its own commit and its `end` waits for nobody (F/late
# names the one written after its stop was passed). F/put names every such sitting put to the owner, since the next one written takes its place on disk
is_yes() { case $1 in pause-[123]|design-approval|architecture|tests|tests-review|consolidation|product|stages) awk '/^stage name=init .*state=start( |$)/ { o = / yeses=1( |$)/ } /^stage name=init .*state=end( |$)/ { o = 0 } END { exit !o }' "$TOP/.vid/metrics-events" 2>/dev/null ;; *) return 1 ;; esac; }
has_yes() { _hy=$(table | awk -F'\t' -v s="$1" '$1 == "sitting" && $2 == s { print $3 "\t" $4 ": " }'); grep -qF "$_hy" "$F/agreed" 2>/dev/null; }
late_yes() { again "$1" || return 1; case $1 in pause-*) grep -qx "$1" "$F/late" 2>/dev/null ;; esac; }
# redrawn: the design approved in an open init is a corrected one: its stop is passed, or the design verb was started again after an end
redrawn() { in_init && { [ "$(current_stop)" -gt 7 ] || awk '/^stage name=design .*state=end( |$)/ { e = 1 } /^stage name=design .*state=start( |$)/ && e { r = 1 } END { exit !r }' "$TOP/.vid/metrics-events"; }; }
current_stop() { standing_json 2>/dev/null | sed -n 's/.*"current":\([0-9]*\).*/\1/p' | head -1; }
# steps <sitting>|own:<sitting> [part]: at most 200 lines a call; ViD's own lines begin `steps: `, the rest is the skills' text
steps() {
  _k=after; _s=$1; case $1 in own:*) _k=own; _s=${1#own:} ;; esac; _p=${2:-1}
  [ -n "$(stop_of "$_s")" ] || die "'$_s' is not a sitting ($(sittings))"
  case $_p in ''|*[!0-9]*|0*) die "'$_p' is not a part's number" ;; esac
  _r=$(cd "$D/.." && pwd -P); [ -f "$_r/skills/vid-create-prd/SKILL.md" ] || { [ "${3:-}" = quiet ] || say "the skills are not beside this script: run the plugin's own copy"; return 0; }
  _m=else; in_init && _m=init
  [ "${vid_tool:-}" != codex ] || echo "steps: read $_r/skills/CODEX.md whole first, if you do not have it in full"
  if [ "$_k" = after ] && [ "$_p" = 1 ] && git -C "$TOP" cat-file -e HEAD:PRD.md 2>/dev/null && awk '/^## /{exit} /^Seed: SEED\.md /{f=1} END{exit !f}' "$PRD" 2>/dev/null && [ -n "$(git -C "$TOP" status --porcelain --ignored -- SEED.md)" ]; then
    echo "steps: SEED.md, the owner's own words, is not in the commit: commit it now, or the spec opens on no other computer"; fi
  _w=$(mktemp -d); : > "$_w/b"; : > "$_w/r"
  [ "$_k" = after ] || printf 'own\t%s\tany\tvid-create-prd\t**Every pause, \n' "$_s" > "$_w/t"
  stepstable | awk -F'\t' -v k="$_k" -v s="$_s" -v m="$_m" '$1 == k && $2 == s && ($3 == "any" || $3 == m)' >> "$_w/t"
  while IFS="$(printf '\t')" read -r _ _ _ _q _h; do
    if [ "$_h" = '*' ]; then echo "steps: then read $_r/skills/$_q/SKILL.md whole$([ "$_q" != vid-design ] || echo ', when the product has a face')" >> "$_w/r"
    else H=$_h awk 'index($0, ENVIRON["H"]) == 1 && !on { on = 1; print; next } on && /^###? / { exit } on' "$_r/skills/$_q/SKILL.md" >> "$_w/b"; fi; done < "$_w/t"
  _n=$(awk 'END { print int((NR + 189) / 190) }' "$_w/b")
  if [ "$_n" = 0 ] && [ ! -s "$_w/r" ]; then echo "steps: nothing is printed after $_s here: go on in the skill in use"
  elif [ "$_p" -gt 1 ] && [ "$_p" -gt "$_n" ]; then rm -rf "$_w"; die "there is no part $_p (1 to $_n)"
  else
    if [ "$_k" = own ]; then echo "steps: how $_s is presented, from ViD's skills; \${CLAUDE_PLUGIN_ROOT} is $_r"; else echo "steps: what follows $_s, up to the next sitting, from ViD's skills; \${CLAUDE_PLUGIN_ROOT} is $_r"; fi
    awk -v p="$_p" 'NR > (p - 1) * 190 && NR <= p * 190' "$_w/b"
    if [ "$_p" -lt "$_n" ]; then echo "steps: end of part $_p of $_n. The next part, run it before you go on: sh \"$D/face.sh\" steps $1 $((_p + 1))"
    else cat "$_w/r"; [ "$_n" = 0 ] || echo "steps: end of part $_p of $_n"; fi; fi
  rm -rf "$_w"; }

# INIT-PHASES section 7: each name begins with its phase, as the page of the overview names it
STOPS='Big decisions: describe the product|Big decisions: the questions|Big decisions: the summary|Product features: the proposal|Product features: the wording|Design: your wishes|Design: the screens|Architecture, and the tests|Final product, and the stages'

# A JSON string from one line of text.
JS='function js(s) { gsub(/\\/, "&&", s); gsub(/"/, "\\\"", s); gsub(/\t/, "\\t", s); gsub(/\r/, "", s); gsub(/[\001-\037]/, "", s); return "\"" s "\"" }'

stop_of() { table | awk -F'\t' -v s="$1" '$1 == "sitting" && $2 == s { print $3 }'; }
closes_of() { table | awk -F'\t' -v s="$1" '$1 == "sitting" && $2 == s { print $7 }'; }
# the sources of a sitting's sections, one a line
sources_of() { table | awk -F'\t' -v s="$1" '$1 == "sitting" { on = ($2 == s); next } on { print $4 }'; }

# --- the standing --------------------------------------------------------
# the standing, written whole by rename; usability (P4): leftovers of cut-off runs go first
standing() {
  find "$F" -maxdepth 1 -name '.standing.*' -mmin +1 -exec rm -f {} + 2>/dev/null || true
  find "$F" -maxdepth 1 -name 'run.*' -mtime +7 -exec rm -f {} + 2>/dev/null || true
  standing_json > "$F/.standing.$$"
  mv -f "$F/.standing.$$" "$F/standing.json"
}

# the standing computed from disk and printed, writing nothing (usability, P9: `waiting` reads it so)
standing_json() {
  ev=$TOP/.vid/metrics-events
  marks=''
  # 1: the PRD holds the person's own first words (its Seed, or SEED.md)
  if [ -f "$TOP/SEED.md" ] || { [ -f "$PRD" ] && awk '/^## Seed/ { on = 1; next } on && /^## / { exit } on && /<!--/ { c = 1 } on && !c && /[^[:space:]]/ && !/^Seed: / { found = 1 } on && /-->/ { c = 0 } END { exit !found }' "$PRD"; }; then marks="$marks 1"; fi
  # 3, 4, 5: the pause's event after the latest create-prd start, or its
  # Ratifications line (the line may trail the event by one pause)
  for n in 1 2 3; do
    e=no
    if [ -f "$ev" ] && awk -v n="$n" '/^stage name=create-prd .*state=start( |$)/ { p = 0 } $0 ~ ("^stage name=create-prd .*state=pause-" n "( |$)") { p = 1 } END { exit !p }' "$ev"; then e=yes; fi
    case $n in 1) sc='thesis+contract' ;; 2) sc='gap answers' ;; 3) sc='final' ;; esac
    if [ "$e" = no ] && [ -f "$PRD" ] && awk -v sc="$sc" '/^## Ratifications/ { on = 1; next } on && /^## / { exit } on && index($0, " — " sc " — ") && $0 ~ /^- [0-9]/ && $0 !~ /\{\{/ { f = 1 } END { exit !f }' "$PRD"; then e=yes; fi
    [ "$e" = yes ] && marks="$marks $((n + 2))"
  done
  # 2: the interview's sitting ended (its answers taken)
  if [ -f "$F/sitting.json" ] && grep -q '"sitting":"interview"' "$F/sitting.json" && grep -q '"state":"ended"' "$F/sitting.json"; then marks="$marks 2"; fi
  # 6: init's technical foundation written (BASELINE.md and ARCHITECTURE.md)
  if [ -f "$TOP/BASELINE.md" ] && [ -f "$TOP/ARCHITECTURE.md" ]; then marks="$marks 6"; fi
  # 7: 0.26.10.29.6 (S1): the design ratified — after the latest start of the design verb, only at its end; with no
  # design event, the design imported (design/), as before; a product with no face leaves no mark
  if [ -f "$ev" ] && grep -qE '^stage name=design .*state=start( |$)' "$ev"; then
    awk '/^stage name=design .*state=start( |$)/ { d = 0 } /^stage name=design .*state=end( |$)/ { d = 1 } END { exit !d }' "$ev" && marks="$marks 7"
  elif [ -d "$TOP/design" ]; then marks="$marks 7"; fi
  # 8: the test list ratified (test-inventory's end event)
  if [ -f "$ev" ] && grep -q '^stage name=test-inventory .*state=end' "$ev"; then marks="$marks 8"; fi
  # 9: the releases cut (stage-cut), or init handed back
  if [ -f "$ev" ] && grep -qE '^stage-cut |^stage name=init .*state=end' "$ev"; then marks="$marks 9"; fi
  # a sitting written for a stop is itself a mark: the stops before it are done
  sit=''; sst=''; ses=''; sstate=''; scl=''
  if [ -f "$F/sitting.json" ]; then
    sit=$(sed -n 's/.*"sitting":"\([a-z0-9-]*\)".*/\1/p' "$F/sitting.json" | head -1)
    sstate=$(sed -n 's/.*"state":"\([a-z]*\)".*/\1/p' "$F/sitting.json" | head -1)
    ses=$(sed -n 's/.*"session":"\([^"]*\)".*/\1/p' "$F/sitting.json" | head -1)
    [ -n "$sit" ] && { sst=$(stop_of "$sit"); scl=$(closes_of "$sit"); }
  fi
  # usability (P8): a stop has sittings when the table holds one for it
  sitstops=$(table | awk -F'\t' '$1 == "sitting" { printf " %s", $3 }')
  # usability (P6): the wait's parts, as the session named them
  wf=''; [ -f "$F/wait" ] && wf=$F/wait
  # usability (P11): each stop's latest line of what was agreed
  af=''; [ -f "$F/agreed" ] && af=$F/agreed
  # usability (P9): what there is to read, from the pages script's index
  pf=''; [ -f "$TOP/.vid/pages/index" ] && pf=$TOP/.vid/pages/index
  # FB-3 D1: the backlog, in ticket mode alone (null elsewhere); a file not there yet is an empty one
  bf=''; [ ! -f "$TOP/.vid/tw/settings" ] || bf=$TOP/.vid/decide/queue/backlog
  ag=0; ! late_yes "$sit" || ag=1
  VID_BF="$bf" VID_PF="$pf" VID_AF="$af" VID_WF="$wf" awk -v marks="$marks" -v sst="${sst:-0}" -v ag="$ag" -v scl="$scl" -v sit="$sit" -v sstate="$sstate" -v ses="$ses" -v stops="$STOPS" -v sitstops="$sitstops" -v fmt="$FORMAT" -v at="$(now)" "$JS"'
  function bit(b) { return "{\"id\":" js(b[1]) ",\"state\":" js(b[3]) ",\"who\":" js(b[4] == "-" ? "" : b[4]) ",\"words\":" js(b[5]) ",\"next\":" js(b[6] == "-" ? "" : b[6]) ",\"note\":" js(b[7] == "-" ? "" : b[7]) ",\"since\":" js(b[8]) ",\"ended\":" js(b[9] == "-" ? "" : b[9]) "}" }
  BEGIN {
    # usability (P9): the paths by the environment, so a backslash in the path of the checkout is kept as written
    pf = ENVIRON["VID_PF"]; af = ENVIRON["VID_AF"]; wf = ENVIRON["VID_WF"]
    n = split(stops, name, "|"); m = split(marks, mk, " ")
    for (i = 1; i <= m; i++) done[mk[i]] = 1
    k = split(sitstops, ss, " "); for (i = 1; i <= k; i++) hassit[ss[i]] = 1
    # where no mark is left, a stop is done when a later one is
    for (i = 1; i < sst; i++) done[i] = 1
    for (i = n; i >= 1; i--) if (done[i]) { for (j = 1; j < i; j++) done[j] = 1; break }
    if (sstate == "ended" && sst > 0 && scl == "yes") done[sst] = 1
    cur = n + 1; for (i = 1; i <= n; i++) if (!done[i]) { cur = i; break }
    turn = (sstate == "waiting" && (sst == cur || (ag && sst < cur))) ? "person" : "vid"
    np = 0; wat = 0; wnow = ""; wst = ""; wwh = ""
    if (wf != "") while ((getline l < wf) > 0) { t = index(l, "\t"); kk = substr(l, 1, t - 1); v = substr(l, t + 1); if (kk == "part") pn[++np] = v; else if (kk == "at") wat = v + 0; else if (kk == "now") wnow = v; else if (kk == "stop") wst = v; else if (kk == "when") wwh = v }
    if (wst != "") wnow = wst
    w = "{\"parts\":["
    for (i = 1; i <= np; i++) w = w (i > 1 ? "," : "") "{\"name\":" js(pn[i]) ",\"state\":" js(i < wat ? "done" : i == wat ? (wst != "" ? "stopped" : "now") : "to come") "}"
    w = w "],\"now\":" js(wnow) ",\"stop\":" js(wst) ",\"written\":" js(wwh) "}"
    if (af != "") while ((getline l < af) > 0) { t = index(l, "\t"); if (t) agl[substr(l, 1, t - 1) + 0] = substr(l, t + 1) }
    pg = "["; npg = 0
    if (pf != "") while ((getline l < pf) > 0) {
      if (split(l, pfd, "\t") != 5) continue
      # a page whose file is gone is left out
      if ((getline probe < pfd[3]) < 0) continue
      close(pfd[3])
      st = "["; if (pfd[5] != "-") { ns2 = split(pfd[5], sn, ","); for (q = 1; q <= ns2; q++) if (sn[q] ~ /^[0-9]+$/) st = st (st == "[" ? "" : ",") (sn[q] + 0) }
      pg = pg (npg++ ? "," : "") "{\"id\":" js(pfd[1]) ",\"title\":" js(pfd[2]) ",\"file\":" js(pfd[3]) ",\"link\":" js(pfd[4] == "-" ? "" : pfd[4]) ",\"stops\":" st "]}"
    }
    pg = pg "]"
    # FB-3 D1: the open items in order; the newest ten done, the newest first (a later line before an earlier one of one second)
    bl = "null"; bf = ENVIRON["VID_BF"]
    if (bf != "") {
      nb = 0; nd = 0; bl = ""
      while ((getline l < bf) > 0) {
        if (split(l, bx, "\t") != 9) continue
        if (bx[3] != "done") { bl = bl (nb++ ? "," : "") bit(bx); continue }
        nd++; for (q = nd; q > 1 && de[q - 1] <= bx[9]; q--) { de[q] = de[q - 1]; dj[q] = dj[q - 1] } de[q] = bx[9]; dj[q] = bit(bx)
      }
      bl = "{\"items\":[" bl "],\"done\":["; for (q = 1; q <= nd && q <= 10; q++) bl = bl (q > 1 ? "," : "") dj[q]
      bl = bl "],\"doneCount\":" nd "}"
    }
    s = "{\"format\":" fmt ",\"written\":" js(at) ",\"current\":" cur ",\"turn\":" js(turn) ",\"sitting\":" js(turn == "person" ? sit : "") ",\"session\":" js(turn == "person" ? ses : "") ",\"next\":" js(cur < n ? name[cur + 1] : "") ",\"wait\":" w ",\"backlog\":" bl ",\"pages\":" pg ",\"stops\":["
    for (i = 1; i <= n; i++) s = s (i > 1 ? "," : "") "{\"n\":" i ",\"name\":" js(name[i]) ",\"state\":" js(done[i] ? "done" : i == cur ? "here" : "todo") ",\"sitting\":" (hassit[i] ? "true" : "false") ",\"agreed\":" js(!done[i] ? "" : (i in agl) ? agl[i] : "Done") "}"
    print s "]}"
    printf "standing: stop %d of %d (%s), turn %s\n", cur, n, (cur <= n ? name[cur] : "all done"), turn > "/dev/stderr"
  }'
}

# --- the wait's parts (usability, P6) --------------------------------------
# characters, not bytes: a byte that continues a letter is not counted
chars() { printf '%s' "$1" | tr -d '\200-\277' | wc -c | tr -d ' '; }
wait_parts() {
  [ $# -ge 1 ] || usage
  case $1 in
    parts)
      shift
      [ $# -ge 2 ] && [ $# -le 8 ] || die "a wait has two to eight parts, not $#"
      W=$F/.wait.$$
      : > "$W"
      for p; do
        p=$(printf '%s' "$p" | tr '\t\n\r' '   ' | sed 's/^ *//; s/ *$//')
        [ -n "$p" ] || { rm -f "$W"; die 'a part has no name'; }
        [ "$(chars "$p")" -le 60 ] || { rm -f "$W"; die "the part '$p' is longer than 60 characters"; }
        printf 'part\t%s\n' "$p" >> "$W"
      done
      printf 'at\t0\nwhen\t%s\n' "$(now)" >> "$W"
      mv -f "$W" "$F/wait" ;;
    at)
      [ $# -ge 2 ] && [ $# -le 3 ] || usage
      [ -f "$F/wait" ] || die 'no parts are named: sh checks/face.sh wait parts "<name>" … first'
      np=$(grep -c '^part	' "$F/wait" || true)
      case $2 in ''|*[!0-9]*) die "'$2' is not a part's number (1 to $np)" ;; esac
      [ "$2" -ge 1 ] && [ "$2" -le "$np" ] || die "there is no part $2 (1 to $np)"
      words=$(printf '%s' "${3:-}" | tr '\t\n\r' '   ')
      W=$F/.wait.$$
      { grep '^part	' "$F/wait"; printf 'at\t%s\n' "$2"; [ -z "$words" ] || printf 'now\t%s\n' "$words"; printf 'when\t%s\n' "$(now)"; } > "$W"
      mv -f "$W" "$F/wait" ;;
    done) [ $# -eq 1 ] || usage; rm -f "$F/wait" ;;
    # FB-3 D2: on, now and stop, for the scripts of a long call
    on|now|stop)
      [ $# -eq 2 ] || usage
      words=$(printf '%s' "$2" | tr '\t\n\r' '   ' | sed 's/^ *//; s/ *$//')
      [ -n "$words" ] || die "wait $1 has no words"
      if [ "$1" != stop ]; then grep -q '^part	' "$F/wait" 2>/dev/null && ! grep -q '^stop	' "$F/wait" || exit 0; fi
      [ "$1" != on ] || grep -qxF "part	$words" "$F/wait" || exit 0
      mkdir -p "$F"
      W=$F/.wait.$$
      { if [ -f "$F/wait" ]; then case $1 in
          on) awk -F'\t' '$1 == "part"' "$F/wait"; printf 'at\t%s\n' "$(grep '^part	' "$F/wait" | grep -nxF "part	$words" | head -n 1 | cut -d: -f1)" ;;
          *) awk -F'\t' '$1 == "part" || $1 == "at"' "$F/wait" ;; esac; fi
        case $1 in now|stop) printf '%s\t%s\n' "$1" "$words" ;; esac; printf 'when\t%s\n' "$(now)"; } > "$W"
      mv -f "$W" "$F/wait" ;;
    *) usage ;;
  esac
  standing
}

# --- changed since you agreed it (0.26.10.29.6, S4) -------------------------
# every line of the PRD's thesis and mechanisms that differs between the commit of the last line under
# ## Ratifications and the file as it stands, by git diff: `N<the line now>` then `W<the line as it was>` a line that
# differs (either may be empty: a new line, a line gone); or one `?<why>` line where nothing can be compared. A
# line's id is its first field (`MECH-02 | …`, `- G1: …`) where it holds a digit
prd_region() { awk '/^## (Thesis|Mechanisms)[[:space:]]*$/ { on = 1; next } /^## / { on = 0 } on && /[^[:space:]]/ && !/^```/' "$1"; }
last_yes() { awk '/^## Ratifications/ { on = 1; next } on && /^## / { exit } on && /^- / && !/\{\{/ { l = $0 } END { print l }' "$PRD" | grep -oE '[0-9a-f]{7,40}' | tail -1 || true; }
changed_since() {
  c=$(last_yes)
  [ -n "$c" ] || { echo '?no ratification is recorded yet'; return 0; }
  C=$(mktemp -d)
  if ! (cd "$TOP" && git show "$c:PRD.md") > "$C/full" 2>/dev/null; then echo "?the last ratification's commit $c is not in this repository"; rm -rf "$C"; return 0; fi
  prd_region "$C/full" > "$C/was"; prd_region "$PRD" > "$C/now"
  # told apart by their own id, never paired by position: an id on both sides is a line changed (its agreed wording
  # below it), on the old side only a line gone, on the new side only a line new; a line with no id is gone or new
  (cd "$C" && git diff --no-index -U0 was now 2>/dev/null) | awk '
    function idof(l,   x) { x = l; sub(/^- /, "", x); if (match(x, /^[A-Z][A-Za-z0-9]*(-[A-Za-z0-9-]+)?( \||:)/)) { x = substr(x, 1, RLENGTH); sub(/( \||:)$/, "", x); if (x ~ /[0-9]/) return x } return "" }
    /^@@/ { on = 1; next }
    !on { next }
    /^-/ { r[++nr] = substr($0, 2); i = idof(r[nr]); if (i != "") rid[i] = nr; next }
    /^\+/ { a[++na] = substr($0, 2); next }
    END {
      for (k = 1; k <= na; k++) { i = idof(a[k]); if (i != "" && (i in rid)) { used[rid[i]] = 1; if (r[rid[i]] == a[k]) continue; print "N" a[k]; print "W" r[rid[i]] } else { print "N" a[k]; print "W" } }
      for (k = 1; k <= nr; k++) if (!(k in used)) { print "N"; print "W" r[k] }
    }'
  rm -rf "$C"
}

# --- what is new since the last approval (PA3-FIXES R2) ----------------------
# each item of the PRD whose statement is new, or not the one it had at the commit of the last line under ## Ratifications, in the effective
# set of both: `<id> TAB New|Changed TAB vid|you TAB <what it rests on>`, the last as pause 3 says it: the words of the person's own answers
# its source: cites (human, not delegated), those since that commit first, two and how many more; or `?<why>`, as changed_since
rules_since() {
  c=$(last_yes); [ -n "$c" ] || { echo '?no ratification is recorded yet'; return 0; }
  (cd "$TOP" && git show "$c:PRD.md") > "$W/then" 2>/dev/null || { echo "?the last ratification's commit $c is not in this repository"; return 0; }
  awk 'function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    function lab(n, l,   i) { for (i = 4; i <= n; i++) if (index(trim(F[i]), l ":") == 1) return trim(substr(trim(F[i]), length(l) + 2)); return "" }
    FNR == 1 { file++; b = ""; p = 5; head = 1 }
    /^## / { head = 0 }
    head && /^grammar:[ \t]*[0-9.]+[ \t]*$/ { p = 4 }
    /^```/ { b = ($0 == "```vid-prd") ? "I" : ($0 == "```vid-prd-answers") ? "A" : ""; next }
    b == "" || /^[ \t]*(#|$)/ { next }
    { n = split($0, F, "|"); id = trim(F[1]); sub(/[ \t]+AMENDED$/, "", id) }
    b == "A" { if (file == 1) old[id] = 1; else { yours[id] = (trim(F[2]) == "human" && lab(n, "delegated") != "yes"); said[id] = lab(n, "A") }; next }
    { t = trim(F[p]) " " lab(n, "table"); gsub(/[ \t]+/, " ", t); if (file == 1) { was[id] = t; next } if (!(id in now)) ord[++no] = id; now[id] = t; src[id] = lab(n, "source") }
    END { for (k = 1; k <= no; k++) { id = ord[k]; isnew = !(id in was); if (!isnew && was[id] == now[id]) continue
        m = split(src[id], E, ","); split("", seen); q = 0; seed = 0
        for (i = 1; i <= m; i++) { e = trim(E[i]); if (e ~ /^seed/) seed = 1
          if (match(e, /^A-[0-9]+/)) e = substr(e, 1, RLENGTH); gsub(/[^A-Za-z0-9_-]+/, " ", e); h = split(e, X, " ")
          for (j = 1; j <= h; j++) if (X[j] ~ /^A-[0-9]+$/ && yours[X[j]] && !seen[X[j]]++) C[++q] = X[j] }
        o = ""; g = 0
        for (r = 0; r < 2; r++) for (i = 1; i <= q; i++) if (((C[i] in old) ? 1 : 0) == r && ++g <= 2) o = o (g > 1 ? "; " : "") said[C[i]]
        if (q > 2) o = o "; and " (q - 2) " more"
        o = q ? "ViD wrote it from your answer" (q > 1 ? "s" : "") ", here in ViD\047s words: " o : seed ? "ViD wrote it from your own description." : "ViD\047s own judgement: no answer of yours says this."
        gsub(/\t/, " ", o); print id "\t" (isnew ? "New" : "Changed") "\t" (q || seed ? "you" : "vid") "\t" o } }' "$W/then" "$PRD"; }

# --- the features at pause 2 (INIT-PHASES R10) ------------------------------
# the overview made first, and read (its data.js, templates/overview-page/DATA.md): `T` a critical trade-off, in the page's order, its feature
# first; `C` a requirement with a current choice; `R` one without; `N` how many more trade-offs, and clear decisions. Nothing where there is no
# OVERVIEW.md, or no page came of it: the sitting then holds every sentence
overview_lines() {
  [ -f "$D/overview.sh" ] && [ -f "$TOP/OVERVIEW.md" ] || return 0
  if ! (cd "$TOP" && sh "$D/overview.sh" page) > "$W/page" 2>&1 || ! grep -q '^overview: ' "$W/page" || [ ! -s "$TOP/.vid/pages/overview/data.js" ]; then
    say 'the overview was not made, so this sitting holds the sentence of every requirement'; return 0; fi
  # read by its quotes, one string after another, in one pass; the escapes the script writes are put out of the way first
  _e1=$(printf '\001'); _e2=$(printf '\002')
  sed -e "s/\\\\\\\\/$_e1/g" -e "s/\\\\\"/$_e2/g" "$TOP/.vid/pages/overview/data.js" | awk 'BEGIN { RS = "\"" }
    NR % 2 { n = length($0); for (i = 1; i <= n; i++) { c = substr($0, i, 1); if (c == "{" || c == "[") { d++; T[d] = c; N[d] = 0; v = 0 } else if (c == "}" || c == "]") d--; else if (c == ",") { v = 0; if (T[d] == "[") N[d]++ } else if (c == ":") v = 1 }; next }
    T[d] == "{" && !v { K[d] = $0; if (d == 3 && $0 == "req") exit; next }
    K[3] == "features" { x = $0; gsub(/\\u003c/, "<", x); gsub(/\001/, "\\", x); gsub(/\002/, "\"", x); p = ""; for (i = 4; i <= d; i++) p = p "." (T[i] == "{" ? K[i] : N[i]); V[p] = x }
    END { for (f = 0; ("." f ".name") in V; f++) { nm = V["." f ".name"]
        for (t = 0; ("." f ".trade." t ".req") in V; t++) { b = "." f ".trade." t "."; print "C\t\t" V[b "req"]
          if (V[b "harm"] != "serious") { mt++; continue }
          print "T\t" nm "\t" V[b "req"] "\t" V[b "q"] "\t" V[b "now"] "\t" V[b "gives"] "\t" V[b "other"] "\t" V[b "better"] "\t" V[b "wrong"] "\t" V[b "undo"] "\t" V[b "often"] "\t" V[b "readers"] }
        for (t = 0; ("." f ".clear." t ".req") in V; t++) { print "C\t\t" V["." f ".clear." t ".req"]; mc++ }
        for (t = 0; ("." f ".again." t) in V; t++) print "R\t" nm "\t" V["." f ".again." t] }
      print "N\t" mt + 0 "\t" mc + 0 }'
  # an entry out of date beside a current one of the same requirement is owed all the same
  awk '/^owed choice / { print "R\t\t" $3 }' "$W/page"
}

# owed_yes (INIT-FIXES-5 F1): in an open init the yes to the whole product comes after the yes before it: 1, with a line, while the
# tidied requirements have had none (no agreed line of it here, no `Owner:` line in the last commit of the newest PRD-HISTORY, named as
# overview.sh orders them)
owed_yes() {
  in_init || return 0
  _oh=$( (cd "$TOP" && ls PRD-HISTORY-*.md 2>/dev/null || :) | awk '{ n = $0; sub(/^PRD-HISTORY-/, "", n); sub(/\.md$/, "", n); print substr(n, 1, 10), substr(n, 12) + 0, $0 }' | sort -k1,1 -k2,2n | sed -n '$s/^[^ ]* [^ ]* //p')
  if [ -n "$_oh" ] && ! grep -q '	What consolidation changed: ' "$F/agreed" 2>/dev/null && ! git -C "$TOP" log -1 --format=%B -- "$_oh" 2>/dev/null | grep -q '^Owner: '; then
    say 'refused — the tidied requirements have had no yes of their own: write the consolidation sitting, ask, and commit them with those words; then write this one (no sitting written)'; return 1; fi
}
# late <what --ready printed> (REVIEW-END): the tests it names as changed after their last reading, counted in the owner's words; nothing where it names none
late() { printf '%s\n' "$1" | awk '/^Changed after the last reading / { n = gsub(/(ROW|HOS|RULE)-[0-9]/, "") } END { if (n) print n (n == 1 ? " test changed after its" : " tests changed after their") " last check, and not checked again" }'; }
# unread <sitting> (SPEC-DEPTH, REQUIRED-STEPS): no yes is asked, here or in the chat, while a reading that comes before it is missing (in an init begun by an older ViD: the yes to the
# test list, its changes or the whole product alone): 1, with what inventory.sh says to do; a sitting that waits and has one missing too is taken away, with its page. Asked before the stops, so that a passed one lets nothing by. RD keeps what that says
unread() {
  RD=''; [ -f "$D/inventory.sh" ] || return 0; _ur=0; RD=$(cd "$TOP" && sh "$D/inventory.sh" lens --ready "$1") || _ur=$?; [ -z "$RD" ] || printf '%s\n' "$RD" >&2; [ "$_ur" != 0 ] || return 0
  _ws=$(sed -n 's/.*"sitting":"\([a-z0-9-]*\)".*/\1/p' "$F/sitting.json" 2>/dev/null | head -1)
  if [ -n "$_ws" ] && grep -q '"state":"waiting"' "$F/sitting.json" && ! (cd "$TOP" && sh "$D/inventory.sh" lens --ready "$_ws") > /dev/null 2>&1; then rm -f "$F/sitting.json" "$F/page.html"; standing; fi
  say 'refused — no sitting is written, and nothing is asked in the chat, until that is done'; return 1
}
# aside: a sitting `settings` that waited when ViD was updated is put away; building asks what it asked
aside() { grep -q '"sitting":"settings"' "$F/sitting.json" 2>/dev/null || return 0; rm -f "$F/sitting.json"; standing; }

# --- writing a sitting ---------------------------------------------------
# DRAFT=1 (usability, P13): only the session's sections given, state drafting, the wait kept
DRAFT=0
write_sitting() {
  S=$1; IN=${2:--}
  STOP=$(stop_of "$S"); [ -n "$STOP" ] || die "'$S' is not a sitting ($(sittings))"
  [ "$DRAFT" = 1 ] || unread "$S" || exit 1
  # SPEC-ON-CODEX R9: in Codex every sitting up to the tests' marks the spec, also one whose stop the map has passed
  [ "$DRAFT" = 1 ] || [ "$STOP" -gt 8 ] || sh "$D/prd.sh" "$PRD" --mark || :
  # 0.26.10.29.6 (S1): a stop the map has passed gets no sitting — nothing written, the one on disk left as it is. The
  # map as the standing shows it, the sitting on disk counted; a re-write at the map's own stop is taken
  pcur=$(current_stop)
  LATE=''
  if [ -n "$pcur" ] && [ "$STOP" -lt "$pcur" ]; then LATE=$S; again "$S" || {
    say "$S is for stop $STOP, which the map has passed: no sitting is written and the one on disk stays; ask in the chat"
    exit 0; }
  fi
  [ "$DRAFT" = 1 ] || [ "$S" != product ] || owed_yes || exit 1
  # SPEC-ON-CODEX R6: the first writing of this sitting, a draft apart, prints how it is presented
  FIRST=yes; [ "$DRAFT" = 0 ] || FIRST=''; ! grep -q "\"sitting\":\"$S\"" "$F/sitting.json" 2>/dev/null || grep -q '"state":"drafting"' "$F/sitting.json" || FIRST=''
  W=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$W"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "face.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
  if [ "$IN" = - ]; then cat > "$W/lines"; else [ -f "$IN" ] || die "no lines file '$IN'"; cp "$IN" "$W/lines"; fi
  # REQUIRED-STEPS rule 5: what is still open, counted by the script, stands beside the question
  case $S in tests|product|stages) _so=''; [ "$DRAFT" = 1 ] || [ ! -f "$D/readings.sh" ] || _so=$(cd "$TOP" && sh "$D/readings.sh" open); if [ -n "$_so" ]; then
    _la=''; [ "$S" = stages ] || _la=$(late "$RD"); _so=$_so${_la:+, $_la}
    SO=$_so awk 'function put() { if (o) { print "item vid-still-open | Still open"; print "value | " ENVIRON["SO"]; o = 0 } } /^[ \t]*(section|empty)[ \t]/ { put(); p = ($2 == "product"); if ($1 == "section" && ($2 == "counted" || $2 == "cuts")) o = 1 }
      { print } p && /^[ \t]*item[ \t]/ { print "detail | Still open: " ENVIRON["SO"]; p = 0 } END { put() }' "$W/lines" > "$W/l2"; cat "$W/l2" > "$W/lines"; fi ;; esac
  # APP-SAYS 6: the plan of stages recommended has more tests than the approved list, or fewer: said with the sum, from pages.sh's count at this commit
  if [ "$S" = stages ] && [ "$DRAFT" = 0 ] && [ -f "$TOP/.vid/pages/cuts-tests" ]; then
    _ts=$(awk -v h="$(git -C "$TOP" rev-parse HEAD 2>/dev/null)" 'h != "" && $1 == h && $2 != $3 { d = $2 - $3; m = d > 0; if (!m) d = -d; o = d == 1 ? "it" : "them"; print $2 ", " d (m ? " more" : " fewer") " than in the list you approved: this plan of stages " (m ? "added " o : "took " o " out") }' "$TOP/.vid/pages/cuts-tests")
    [ -z "$_ts" ] || { SO=$_ts awk 'function put() { if (o) { print "item vid-tests-in-all | Tests in all"; print "value | " ENVIRON["SO"]; o = 0 } } /^[ \t]*(section|empty)[ \t]/ { put(); if ($1 == "section" && $2 == "cuts") o = 1 } { print } END { put() }' "$W/lines" > "$W/l2"; cat "$W/l2" > "$W/lines"; }; fi
  : > "$W/pause"; : > "$W/score"
  # usability (P8): PRD.md and its pause material only where a section is filled by a script
  if [ "$DRAFT" = 0 ] && sources_of "$S" | grep -qvx session; then
    [ -f "$PRD" ] || die "$S needs PRD.md in $TOP"
    # the material prints whether or not gaps remain; the exit is not ours
    (cd "$TOP" && sh "$D/prd.sh" PRD.md --pause > "$W/pause" 2>/dev/null) || true
    grep -q '^pause material ' "$W/pause" || die "prd.sh --pause printed no pause material for $PRD"
    if sources_of "$S" | grep -qx scorecard; then
      # the scorecard as the skill presents it: against the previous pause's PRD where it is saved
      prev=''; [ -f "$TOP/.vid/scorecard-previous.md" ] && prev=.vid/scorecard-previous.md
      (cd "$TOP" && sh "$D/scorecard.sh" PRD.md ${prev:+--previous "$prev"} > "$W/score" 2>/dev/null) || die 'scorecard.sh failed on PRD.md'
    fi
  fi
  : > "$W/ov"; [ "$DRAFT" = 1 ] || [ "$S" != pause-2 ] || overview_lines > "$W/ov"
  : > "$W/changed"
  if [ "$DRAFT" = 0 ] && sources_of "$S" | grep -qx changed; then changed_since > "$W/changed"; fi
  : > "$W/since"; if [ "$DRAFT" = 0 ] && sources_of "$S" | grep -qx plain-changed; then rules_since > "$W/since"
    ! grep -q '^?' "$W/since" || { say "what is new since the last approval is not listed: $(sed -n 's/^?//p' "$W/since")"; : > "$W/since"; }; fi
  table > "$W/table"
  sess=${CLAUDE_CODE_SESSION_ID:-}   # in Codex, lib/tool.sh's
  [ -n "$sess" ] || die 'no CLAUDE_CODE_SESSION_ID: a sitting carries the session that wrote it'
  awk -F'\t' -v draft="$DRAFT" -v S="$S" -v STOP="$STOP" -v sess="$sess" -v fmt="$FORMAT" -v at="$(now)" -v W="$W" "$JS"'
  function bad(m) { printf "ViD face: refused — line %d: %s (no sitting written)\n", FNR, m > "/dev/stderr"; err = 1; exit 1 }
  function trim(s) { sub(/^[[:space:]]+/, "", s); sub(/[[:space:]]+$/, "", s); return s }
  function rest(s,   i) { i = index(s, " | "); return i ? trim(substr(s, i + 3)) : "" }
  function okid(s) { return s ~ /^[A-Za-z0-9][A-Za-z0-9_.~-]*$/ }
  # 0.26.10.29.6 (S7): the first of ViD'"'"'s own words (whole words, a plural too) or an id in the forms of its ids, a text holds, or ""
  function plainck(t,   lw, u, n, i, vw) {
    if (match(t, /(^|[^A-Za-z0-9_-])((REQ|INV|RULE|DIF|EXC|SUP|ROW|HOS|FEAT|OQ|STAGE|MECH|DIM|GAP|DEPLOY)-[A-Za-z0-9]+|(A|D|F)-[0-9]+)/)) { u = substr(t, RSTART, RLENGTH); sub(/^[^A-Za-z]/, "", u); return u }
    u = " " t " "; gsub(/[^A-Za-z0-9]/, " ", u); if (index(u, " T0 ")) return "T0"
    lw = " " tolower(t) " "; gsub(/[^a-z0-9]/, " ", lw)
    n = split("court courts frame frames genus genera recognition compaction arm arms tier tiers lens lenses ledger ledgers", vw, " ")
    for (i = 1; i <= n; i++) if (index(lw, " " vw[i] " ")) return vw[i]
    return ""
  }
  function additem(sec, id, text,   k) {
    if ((sec, id) in seen) { dup = 1; return }
    seen[sec, id] = 1; k = ++ni[sec]; iid[sec, k] = id; itx[sec, k] = text; nd[sec, k] = 0; nc[sec, k] = 0; irec[sec, k] = ""; ival[sec, k] = ""; norec[sec, k] = 0; alone[sec, k] = (skind[sec] == "alone"); iabout[sec, k] = ""; ilook[sec, k] = ""
    # 0.26.10.29.6 (S1): a section of fixed choices gives them to every item
    if (sfch[sec] != "") { nf2 = split(sfch[sec], fc2, "|"); for (j2 = 1; j2 <= nf2; j2++) ch[sec, k, ++nc[sec, k]] = fc2[j2] }
  }
  # the act a list'"'"'s or a finding'"'"'s recommendation names (usability, P1): its number, the words after it in mw
  function matchact(s, k,   r, lr, j, lab, ll, after, best, bl) {
    r = irec[s, k]; lr = tolower(r); best = 0; bl = 0; mw = ""
    for (j = 1; j <= nac[s]; j++) {
      lab = aclab[s, j]; ll = length(lab)
      if (r == "" || substr(lr, 1, ll) != tolower(lab)) continue
      after = substr(r, ll + 1)
      # usability (P1): after the label, the end, or a colon, a full stop, a comma, a semicolon or a dash, hyphen, en or em (spaces before
      # it allowed); a space then a word is no match
      if ((after ~ /^[[:space:]]*$/ || after ~ /^[[:space:]]*(:|\.|,|;|-|–|—)/) && ll > bl) { best = j; bl = ll; mw = after }
    }
    return best
  }
  # an item of the plain sentences: the sentence, its rule beside it
  function plainitem(s, id, iid2,   f, ps, rl, c) { split(pl["plain", pk2[id]], f, " \\| "); ps = f[2]; sub(/^plain: /, "", ps); rl = f[3] (f[4] ~ /^table: / ? " | " f[4] : ""); sub(/^rule: /, "", rl)
    if (ps == "(none)" || ps == "") { additem(s, iid2, rl); c = ni[s]; det[s, c, ++nd[s, c]] = "No plain sentence yet: this is the rule as written" } else { additem(s, iid2, ps); c = ni[s]; det[s, c, ++nd[s, c]] = "The rule: " rl } }
  # PA3-FIXES: a counted line of the scorecard as the person reads it: in words, without the figures that are empty (`=-`)
  function said(v,   a, n, i, o, x) { n = split(v, a, " · "); o = ""
    for (i = 1; i <= n; i++) { x = a[i]; sub(/ \([^()]*=-\)/, "", x); if (x ~ /=-( |$)/) continue
      sub(/owner-record changes since the previous version \([^)]*\):/, "your answers since the previous version:", x); sub(/ promoted=/, ", confirmed=", x); sub(/ changed=/, ", changed=", x); sub(/untraced values/, "numbers with no source", x)
      sub(/demand items whose fail-if has more than one clause/, "requirements that can fail in more than one way", x); sub(/demand items with no fail-if/, "requirements that name no failure", x); sub(/no demand item/, "no requirement", x)
      sub(/authoritative resting only on seed or thesis/, "resting only on your description or the summary", x); gsub(/=/, " ", x); o = o (o == "" ? "" : " · ") x }
    return o }
  # what rests on a choice, from the counts of prd.sh --pause ("grounds T0 0 · T1 2 · T2 0 (items …)"), in plain words
  function resting(t,   g, n) { split(trim(t), g, " "); n = g[3] + g[6] + g[9]; if (!n) return ""
    return n (n == 1 ? " requirement rests on it" : " requirements rest on it") (g[3] + 0 == 0 ? "" : n == 1 ? ", and it must never break" : ", " g[3] " of them must never break") }
  # INIT-PHASES R10: the features at pause 2: the critical trade-offs in full, then each requirement with no current choice, then how many more
  # are on the page; and the closing line, which claims no more than was shown
  function features(s,   k, f, id, x, c, n) {
    for (k = 1; k <= pn["plain"]; k++) { id = pl["plain", k]; sub(/ \|.*/, "", id); id = trim(id); pk2[id] = k; po2[k] = id }
    for (k = 1; k <= novl; k++) { split(ovl[k], f, "\t"); id = f[3]; x = ++ntr[id] > 1 ? id "~" ntr[id] : id; additem(s, x, f[4]); c = ni[s]
      if (f[2] != "") det[s, c, ++nd[s, c]] = "Feature: " f[2]
      det[s, c, ++nd[s, c]] = "ViD plans: " f[5]; det[s, c, ++nd[s, c]] = "Gives up: " f[6]; det[s, c, ++nd[s, c]] = "Another way: " f[7]; det[s, c, ++nd[s, c]] = "Better at: " f[8]
      det[s, c, ++nd[s, c]] = "If the plan is wrong for you: " f[9]
      det[s, c, ++nd[s, c]] = "Critical" (f[10] == "no" ? ", cannot be undone" : f[10] == "hard" ? ", hard to undo" : f[10] == "easy" ? ", easy to undo" : "") (f[11] == "" ? "" : ", comes up " (f[11] == "yearly" ? "about yearly" : f[11])) (f[12] == "one" ? "; one of two readers calls it critical" : "")
      if (id in plainof) det[s, c, ++nd[s, c]] = "The requirement: " plainof[id] }
    for (k = 1; k <= novr; k++) { id = ovr[k]; if (!(id in pk2) || shownp[id]++) continue; plainitem(s, id, (id in ntr) ? id "~plain" : id); if (ovf[id] != "") det[s, ni[s], ++nd[s, ni[s]]] = "Feature: " ovf[id] }
    for (k = 1; k <= pn["plain"]; k++) { id = po2[k]; if ((id in ovc) || shownp[id]++) continue; plainitem(s, id, id) }
    n = novl + 0; c = ovt + ovk
    if (c) { additem(s, "on-the-page", ovt " more trade-off" (ovt == 1 ? "" : "s") ", " ovk " clear decision" (ovk == 1 ? "" : "s") ", on the page"); det[s, ni[s], ++nd[s, ni[s]]] = "Each stands on the page under its feature. Open any of them, and say what you want changed" }
    stitle[s] = "The features, and the choices in them"
    sclose = "I approve the features as shown. " n " choice" (n == 1 ? " was" : "s were") " put in front of me" (c ? "; the other " c (c == 1 ? " is" : " are") " on the page." : ".") }
  # usability (P1): the answer an item starts at, and who set it
  function preset(s, k,   r, best, w) {
    pby = ""
    if (alone[s, k] || norec[s, k]) return ""
    r = irec[s, k]
    if (skind[s] == "questions") { if (r != "") { pby = "vid"; return "choose:" r } return "" }
    if (skind[s] != "list" && skind[s] != "objections") return ""
    best = matchact(s, k); w = mw
    if (best) {
      pby = "vid"
      # usability (P1): the words of a button follow a colon; any other mark after the label carries none
      if (w ~ /^[[:space:]]*:/) { sub(/^[[:space:]]*:[[:space:]]*/, "", w); w = trim(w) } else w = ""
      return (acwd[s, best] && w != "") ? acid[s, best] ":" w : acid[s, best]
    }
    if (sstand[s] != "-" && sstand[s] != "") { pby = "standing"; return sstand[s] }
    return ""
  }
  FILENAME == W "/table" {
    if ($1 == "sitting") { cur = $2; if (cur == S) { stitle0 = $4; ssend = $5; sclose = ($6 == "-") ? "" : $6; sready = $8 } next }
    if (cur != S) next
    ns++; sid[ns] = $2; skind[$2] = $3; ssrc[$2] = $4; stitle[$2] = $5; sacts[$2] = $6; sstand[$2] = $7; pos[$2] = ns
    nac[$2] = ($6 == "-") ? 0 : split($6, ac, ",")
    for (j = 1; j <= nac[$2]; j++) { p = index(ac[j], "="); acid[$2, j] = substr(ac[j], 1, p - 1); lab = substr(ac[j], p + 1); acbang[$2, j] = (lab ~ /!$/); sub(/!$/, "", lab); acwd[$2, j] = (lab ~ /\+$/); sub(/\+$/, "", lab); aclab[$2, j] = lab; if (acid[$2, j] == "choose") haschoose[$2] = 1 }
    # 0.26.10.29.6 (S1, S2, S10): the section'"'"'s own rules, the eighth column
    nfx = split($8, tfx, ";")
    for (j = 1; j <= nfx; j++) { p = index(tfx[j], "="); fk = p ? substr(tfx[j], 1, p - 1) : tfx[j]; fv = p ? substr(tfx[j], p + 1) : ""
      if (fk == "rec") srec[$2] = 1; else if (fk == "one") sone[$2] = 1; else if (fk == "nolook") snolook[$2] = 1; else if (fk == "then") sthen[$2] = 1; else if (fk == "why") swhy[$2] = fv
      else if (fk == "choices") sfch[$2] = fv; else if (fk == "detail") sfdet[$2] = fv }
    next
  }
  # INIT-PHASES R10: what overview_lines read of the page
  FILENAME == W "/ov" { ovm = 1; if ($1 == "C") ovc[$3] = 1; else if ($1 == "R") { ovr[++novr] = $3; ovf[$3] = $2 } else if ($1 == "N") { ovt = $2; ovk = $3 } else ovl[++novl] = $0; next }
  # 0.26.10.29.6 (S4): the lines changed since the last ratification
  FILENAME == W "/changed" {
    if ($0 ~ /^\?/) { chwhy = substr($0, 2); next }
    if ($0 ~ /^N/) { chn[++nch] = substr($0, 2); next }
    if ($0 ~ /^W/) { chw[nch] = substr($0, 2) }
    next
  }
  # PA3-FIXES R2: what is new since the last approval, and what it rests on
  FILENAME == W "/since" { snote[$1] = $2 " since your last approval. " $4; srank[$1] = ($3 == "vid" ? 1 : 3) + ($2 != "New"); next }
  FILENAME == W "/pause" {
    if ($0 ~ /^size: /) { psec = ""; line = substr($0, 7); nsz = split(line, kv, " "); for (i = 1; i <= nsz; i++) { sep = index(kv[i], "="); abt = 0; if (!sep) { sep = index(kv[i], "≈"); abt = sep > 0 } if (!sep) { szv[last] = szv[last] " " kv[i]; continue } last = substr(kv[i], 1, sep - 1); szk[++nk] = last; szv[last] = (abt ? "about " : "") substr(kv[i], sep + (abt ? length("≈") : 1)) } next }
    if ($0 ~ /^questions \(must-never-break/) { psec = "questions"; pcount["questions"] = $0; next }
    if ($0 ~ /^questions of the critic /) { psec = "putoff"; next }
    if ($0 ~ /^new ViD decisions /) { psec = "decisions"; next }
    if ($0 ~ /^sensitive /) { psec = "sensitive"; next }
    if ($0 ~ /^near-duplicates /) { psec = "duplicates"; next }
    if ($0 ~ /^features: /) { psec = "features"; next }
    if ($0 ~ /^plain sentences /) { psec = "plain"; next }
    # usability (P7): each failure clause ViD'"'"'s draft would remove (0.26.10.29.3 prints them last)
    if ($0 ~ /^owner questions/) { psec = "withdrawn"; next }
    # docs/specs/SPEC-DETAIL-SPEC.md (R9, R11): the serious risks accepted, the delegated answers, and what has no words or is left out
    if ($0 ~ /^serious risks the owner accepted: /) { psec = "risks"; next }
    if ($0 ~ /^answers under the owner.s delegation: /) { psec = "delegated"; next }
    if ($0 ~ /^the list: [0-9]+ lines, /) { split($0, f, ", "); lnw = f[2] + 0; llo = f[3] + 0; hlist = 1 }
    if ($0 !~ /^  /) { psec = ""; next }
    if (psec == "") next
    pl[psec, ++pn[psec]] = substr($0, 3)
    next
  }
  FILENAME == W "/score" {
    if ($0 ~ /^flags: /) { scq[++nsc] = "flags"; scv["flags"] = substr($0, 8); scdone = 1; next }
    if ($0 ~ /^candidates/) { scdone = 1 }
    if (scdone || $0 !~ / \| (counted|judged) +\| /) next
    q = trim(substr($0, 1, index($0, "|") - 1)); v = $0; sub(/^[^|]*\|[^|]*\| /, "", v)
    scq[++nsc] = q; scv[q] = trim(v); next
  }
  {
    raw = $0; sub(/\r$/, "", raw); line = trim(raw)
    if (line == "") next
    split(line, w, " "); kw = w[1]; arg = w[2]
    # 0.26.10.29.6 (S7): words the person reads, holding one of ViD'"'"'s own words or an id: flagged, never refused
    if (kw ~ /^(item|detail|recommend|choice|value|says|empty|judged)$/) { pw = plainck(rest(line)); if (pw != "") notice = notice (notice == "" ? "" : ", ") "line " FNR " (" pw ")" }
    if (kw == "section") {
      if (!(arg in skind)) bad("section \"" arg "\" is not one this sitting has (" S ")")
      if (arg in given) bad("section \"" arg "\" given twice")
      # 0.26.10.29.6 (S2): of a script'"'"'s section the session gives only a near-duplicate pair'"'"'s recommendation
      if (ssrc[arg] == "duplicates") { given[arg] = 1; csec = ""; citem = 0; rsec = arg; rpair = ""; next }
      if (ssrc[arg] != "session") bad("section \"" arg "\" is printed by a script; the session does not write it")
      given[arg] = 1; csec = arg; citem = 0; rsec = ""; next
    }
    if (rsec != "") {
      if (kw == "item") {
        if (line != "item " arg) bad("item " arg " in section \"" rsec "\": a pair takes no words of the session, only its recommendation under it")
        if (arg in prec) bad("pair " arg " given twice"); rpair = arg; prec[arg] = ""; precat[arg] = FNR; pord[++npord] = arg; next }
      # 0.26.10.29.6 (S10): where to look, by the same rules as elsewhere; the pairs stand in the order the session names them
      if (kw == "look" && rpair != "") {
        t = rest(line)
        if (t != "An open finding" && t != "Shapes a rule that must never break" && t != "No recommendation") bad("look gives \"" t "\": the why is one of An open finding, Shapes a rule that must never break, No recommendation")
        if (rpair in plook) bad("pair " rpair " has one look line")
        for (j = 1; j < npord; j++) if (!(pord[j] in plook)) bad("pair " rpair " points where to look but follows " pord[j] ", which does not: the pointed items come first")
        plook[rpair] = t; next }
      if (kw == "recommend" && rpair != "") {
        if (prec[rpair] != "") bad("pair " rpair " has one recommendation")
        t = rest(line); if (t != "Merge" && t != "Keep apart" && t != "none") bad("pair " rpair ": the recommendation is Merge, Keep apart or none, not \"" t "\"")
        prec[rpair] = t; next }
      if (kw != "section" && kw != "empty") bad("\"" kw "\" in section \"" rsec "\": the session gives a pair only `item <a>~<b>`, one `recommend | Merge`, `Keep apart` or `none`, and at most one `look | <why>`")
      rsec = ""
    }
    if (kw == "empty") {
      if (!(arg in skind) || ssrc[arg] != "session") bad("\"" arg "\" is not a section the session writes at " S)
      if (arg in given) bad("section \"" arg "\" given twice")
      given[arg] = 1; isempty[arg] = 1; why[arg] = rest(line); csec = ""; citem = 0; next
    }
    if (kw == "item") {
      if (csec == "") bad("an item outside a section")
      if (!okid(arg)) bad("item id \"" arg "\" is not an id")
      t = rest(line); if (t == "") bad("item " arg " has no words")
      if (sone[csec] && ni[csec] >= 1) bad("section \"" csec "\" takes one item at a writing; write the sitting again for the next")
      dup = 0; additem(csec, arg, t); if (dup) bad("item id \"" arg "\" given twice")
      citem = ni[csec]; next
    }
    if (kw == "detail" || kw == "recommend" || kw == "choice" || kw == "value") {
      if (!citem) bad(kw " with no item above it")
      t = rest(line); if (t == "") bad(kw " with no words")
      if (kw == "detail") det[csec, citem, ++nd[csec, citem]] = t
      if (kw == "recommend") { if (skind[csec] == "text" || skind[csec] == "figures") bad("a recommendation in a " skind[csec] " section")
        # LAST-FIXES-22, 8: the two old button words are not taken as words beside a button; a sitting saved with them stays as it is
        if (S == "design-lines" && match(t, /^(Design|PRD) wins/)) bad("the recommendation \"" t "\" begins with a button'"'"'s old words, \"" substr(t, 1, RLENGTH) "\": write \"" (t ~ /^D/ ? "As drawn" : "As the requirement says") "\"")
        if (t == "none") { norec[csec, citem] = 1; irec[csec, citem] = "" } else { irec[csec, citem] = t; norec[csec, citem] = 0 }
        # 0.26.10.29.6 (S1): a question offers what it can be answered with: its fixed choices, or choices at all
        if (t != "" && t != "none" && (skind[csec] == "questions" || skind[csec] == "alone")) {
          if (!haschoose[csec]) bad("a recommendation in section \"" csec "\", which offers no choices (recommend | none, or nothing)")
          if (sfch[csec] != "" && index("|" sfch[csec] "|", "|" t "|") == 0) bad("the recommendation \"" t "\" is not one of section \"" csec "\"'"'"'s choices (" sfch[csec] ")") } }
      if (kw == "choice") { if (skind[csec] != "questions" && skind[csec] != "alone") bad("a choice outside a questions or an alone section")
        if (!haschoose[csec]) bad("a choice in section \"" csec "\", which offers no choices")
        if (sfch[csec] != "") bad("section \"" csec "\"'"'"'s choices are fixed (" sfch[csec] "); it takes none of the session'"'"'s")
        ch[csec, citem, ++nc[csec, citem]] = t }
      # 0.26.10.29.6 (S1): the figure shown for an item of a figures section the session writes
      if (kw == "value") { if (skind[csec] != "figures") bad("a value outside a figures section"); ival[csec, citem] = t }
      next
    }
    # 0.26.10.29.6 (S10): where to look, by one of three counted rules; the pointed items first in their section
    if (kw == "look") {
      if (!citem) bad("look with no item above it")
      if (snolook[csec]) bad("look in section \"" csec "\": this sitting does not use it (its own section holds what needs the person)")
      if (skind[csec] != "questions" && skind[csec] != "list" && skind[csec] != "objections" && skind[csec] != "alone") bad("look on an item of a " skind[csec] " section, which takes no answer")
      t = rest(line)
      if (t != "An open finding" && t != "Shapes a rule that must never break" && t != "No recommendation") bad("look gives \"" t "\": the why is one of An open finding, Shapes a rule that must never break, No recommendation")
      for (j = 1; j < citem; j++) if (ilook[csec, j] == "") bad("item " iid[csec, citem] " points where to look but follows " iid[csec, j] ", which does not: the pointed items come first")
      ilook[csec, citem] = t; next
    }
    if (kw == "alone" && okid(arg)) { solo[arg] = FNR; next }
    if (kw == "alone") {
      if (!citem) bad("alone with no item above it")
      if (skind[csec] != "questions" && skind[csec] != "list" && skind[csec] != "objections" && skind[csec] != "alone") bad("alone on an item of a " skind[csec] " section, which takes no answer")
      alone[csec, citem] = 1; next
    }
    if (kw == "about") {
      if (!citem) bad("about with no finding above it")
      if (skind[csec] != "objections") bad("about belongs under a finding, not an item of a " skind[csec] " section")
      t = rest(line); if (t !~ /^[A-Za-z0-9][A-Za-z0-9_.~-]*\/[A-Za-z0-9][A-Za-z0-9_.~-]*$/) bad("about names \"" t "\", not <section id>/<item id>")
      iabout[csec, citem] = t; next
    }
    if (kw == "says") {
      if (!okid(arg)) bad("says names \"" arg "\", which is not an id")
      t = rest(line); if (t == "") bad("says " arg " with no words")
      says[arg] = t; saysat[arg] = FNR; next
    }
    if (kw == "judged") {
      if (!("scorecard" in skind)) bad("judged lines belong to pauses 2 and 3")
      jq[arg] = rest(line); next
    }
    if (kw == "plain-changed") {
      if (!("plain" in skind) || ssrc["plain"] != "plain-changed") bad("plain-changed belongs to pause 3")
      havepc = 1; x = line; sub(/^plain-changed[[:space:]]*/, "", x); sub(/[[:space:]]*\|[[:space:]]*none$/, "", x)
      if (x == "none" || x == "") next
      m = split(x, ids, /[ ,]+/); for (i = 1; i <= m; i++) if (ids[i] != "") pc[ids[i]] = 1
      next
    }
    bad("\"" kw "\" is not a line this script reads")
  }
  END {
    if (err) exit 1
    for (i = 1; i <= ns; i++) { s = sid[i]; if (!draft && ssrc[s] == "session" && !(s in given)) { FNR = 0; printf "ViD face: refused — section \"%s\" (%s) is neither given nor declared empty (no sitting written)\n", s, stitle[s] > "/dev/stderr"; exit 1 } }
    for (i = 1; i <= ns; i++) { s = sid[i]; if (ssrc[s] == "session" && (s in given) && !(s in isempty) && ni[s] == 0) { printf "ViD face: refused — section \"%s\" has no item; declare it empty instead (no sitting written)\n", s > "/dev/stderr"; exit 1 } }
    if (!draft && ("plain" in skind) && ssrc["plain"] == "plain-changed" && !havepc) { printf "ViD face: refused — pause 3 names the items whose plain sentences it shows: plain-changed <ids> or plain-changed none (no sitting written)\n" > "/dev/stderr"; exit 1 }
    szname["demand"] = "Requirements"; szname["pilot"] = "In the first version"; szname["features"] = "Features"; szname["largest"] = "The largest features"
    # the plain sentence of each item, for near-duplicate pairs; the plain sentence alone, for a withdrawn clause
    for (k = 1; k <= pn["plain"]; k++) { split(pl["plain", k], f, " \\| "); pid = trim(f[1]); ps = f[2]; sub(/^plain: /, "", ps); rl = f[3]; sub(/^rule: /, "", rl); plainof[pid] = (ps == "(none)" || ps == "") ? rl : ps; if (ps != "(none)" && ps != "") plainonly[pid] = ps }
    # the script sections, from prd.sh --pause and scorecard.sh
    for (i = 1; i <= ns; i++) {
      s = sid[i]; src = ssrc[s]
      if (src == "session" || draft) continue
      if (src == "size") {
        for (k = 1; k <= pn["features"]; k++) { split(pl["features", k], f, " \\| "); fname[trim(f[1])] = trim(f[3]) }
        for (k = 1; k <= nk; k++) { q = szk[k]; v = szv[q]; if (q == "grader-batches") continue   # PA3-FIXES R9: no figure for the person
          if (q == "largest") for (fx in fname) gsub(fx, fname[fx], v); additem(s, q, (q in szname) ? szname[q] : q); ival[s, ni[s]] = v }
      }
      if (src == "scorecard") { for (k = 1; k <= nsc; k++) { q = scq[k]; v = (q in jq) ? jq[q] : said(scv[q]); if (v == "") continue; additem(s, q, q); ival[s, ni[s]] = v }
        if (hlist) { additem(s, "no-words", "Cases without words in a requirement"); ival[s, ni[s]] = lnw; additem(s, "left-out", "Cases left out on purpose"); ival[s, ni[s]] = llo } }
      # where a pause has a sensitive section they stand there, else under Decided for you
      if (src == "sensitive" || (src == "decisions" && !("sensitive" in skind))) late = 1; else late = 0
      if (src == "questions") for (k = 1; k <= pn["questions"]; k++) {
        x = pl["questions", k]; p = index(x, " — "); hd = substr(x, 1, p - 1); x = substr(x, p + length(" — "))
        split(hd, h, " "); n3 = split(x, f, " \\| ")
        additem(s, h[1], trim(f[1])); c = ni[s]
        for (j = 2; j <= n3; j++) { if (f[j] ~ /^recommended: /) { r = f[j]; sub(/^recommended: /, "", r); irec[s, c] = trim(r); ch[s, c, ++nc[s, c]] = trim(r) } else det[s, c, ++nd[s, c]] = trim(f[j]) }
        det[s, c, ++nd[s, c]] = "asks " h[2]; if (h[1] in solo) { alone[s, c] = 1; delete solo[h[1]] }
      }
      if (src == "decisions") for (k = 1; k <= pn["decisions"]; k++) {
        n3 = split(pl["decisions", k], f, " \\| "); id = trim(f[1]); sub(/ \(revised\)$/, "", id); a = f[n3]; sub(/^A: /, "", a)
        additem(s, id, trim(a)); c = ni[s]; x = resting(f[3]); if (x != "") det[s, c, ++nd[s, c]] = x; if (pl["decisions", k] ~ /^[^|]*\(revised\)/) det[s, c, ++nd[s, c]] = "revised since it was shown"
      }
      if (src == "sensitive") for (k = 1; k <= pn["sensitive"]; k++) {
        split(pl["sensitive", k], f, " \\| "); id = trim(f[1]); t = (id in plainof) ? plainof[id] : id
        additem(s, id, t); c = ni[s]; det[s, c, ++nd[s, c]] = "Rests on a choice of ViD\047s, not on an answer of yours"
      }
      if (late) {   # q: additem sets k
        for (q = 1; q <= pn["risks"]; q++) { n3 = split(pl["risks", q], f, " \\| "); additem(s, trim(f[1]), trim(f[3])); c = ni[s]; det[s, c, ++nd[s, c]] = "A serious risk you accepted" }
        for (q = 1; q <= pn["delegated"]; q++) { x = pl["delegated", q]; p = index(x, " | "); r = substr(x, p + 3); sub(/^A: /, "", r); additem(s, trim(substr(x, 1, p - 1)), r); c = ni[s]; det[s, c, ++nd[s, c]] = "Answered for you, under your delegation" }
      }
      # 0.26.10.29.6 (S2, S10): the pairs the session named first, in its order, with its recommendation and look; then any
      # it did not name, in the order prd.sh prints them (refused below for want of a recommendation)
      if (src == "duplicates") {
        for (k = 1; k <= pn["duplicates"]; k++) { split(pl["duplicates", k], f, " \\| "); pr = trim(f[1]); split(pr, ab, / ~ /); pk[ab[1] "~" ab[2]] = k }
        npo = 0; for (j = 1; j <= npord; j++) if (pord[j] in pk) po[++npo] = pk[pord[j]]
        for (k = 1; k <= pn["duplicates"]; k++) { split(pl["duplicates", k], f, " \\| "); pr = trim(f[1]); split(pr, ab, / ~ /); if (!((ab[1] "~" ab[2]) in prec)) po[++npo] = k }
        for (q = 1; q <= npo; q++) {
          k = po[q]
          split(pl["duplicates", k], f, " \\| "); pr = trim(f[1]); split(pr, ab, / ~ /)
          additem(s, ab[1] "~" ab[2], ((ab[1] in plainof) ? plainof[ab[1]] : ab[1]) " — and — " ((ab[2] in plainof) ? plainof[ab[2]] : ab[2])); c = ni[s]
          det[s, c, ++nd[s, c]] = ab[1] " and " ab[2] ": " trim(f[2])
          x = iid[s, c]; if (x in prec) { pused[x] = 1; if (prec[x] == "none") norec[s, c] = 1; else irec[s, c] = prec[x]; if (x in plook) ilook[s, c] = plook[x] }
        }
      }
      if (src == "duplicates") for (x in prec) {
        if (prec[x] == "") { printf "ViD face: refused — line %d: pair %s has no recommendation under it (Merge, Keep apart or none) (no sitting written)\n", precat[x], x > "/dev/stderr"; exit 1 }
        if (!(x in pused)) { printf "ViD face: refused — line %d: pair %s is not one prd.sh --pause prints (no sitting written)\n", precat[x], x > "/dev/stderr"; exit 1 }
      }
      if (src == "features") for (k = 1; k <= pn["features"]; k++) {
        split(pl["features", k], f, " \\| "); additem(s, trim(f[1]), trim(f[3])); c = ni[s]; pd = trim(f[4]); sub(/^pilot demand /, "", pd); t0 = trim(f[5]); sub(/^T0 /, "", t0)
        det[s, c, ++nd[s, c]] = pd " in the first version · " t0 " must never break"
      }
      if (src == "plain" && ovm) features(s)
      if (src == "plain" && !ovm) for (k = 1; k <= pn["plain"]; k++) { split(pl["plain", k], f, " \\| "); id = trim(f[1]); pk2[id] = k; plainitem(s, id, id) }
      # PA3-FIXES R2: what no answer of the person says, the new, the changed, each with what it rests on; then what the session named besides
      if (src == "plain-changed") for (r = 1; r <= 5; r++) for (q = 1; q <= pn["plain"]; q++) {
        split(pl["plain", q], f, " \\| "); id = trim(f[1]); if (((id in srank) ? srank[id] : (id in pc) ? 5 : 0) != r) continue
        pk2[id] = q; plainitem(s, id, id); c = ni[s]; if (r < 5) { det[s, c, 2] = det[s, c, 1]; det[s, c, 1] = snote[id]; nd[s, c] = 2 }
      }
      # usability (P7): one item a withdrawn clause, <requirement>~<clause>; the words a says line gives first
      if (src == "withdrawn") for (k = 1; k <= pn["withdrawn"]; k++) {
        x = trim(pl["withdrawn", k]); split(x, f, " ")
        if (f[1] == "arm" && f[3] == "of" && f[2] ~ /^[0-9]+$/ && okid(f[4])) { id = f[4] "~" f[2]; t = (f[4] in plainonly) ? plainonly[f[4]] : f[4] } else { id = "withdrawn-" k; t = x }
        additem(s, id, t); c = ni[s]
        if (id in says) { det[s, c, ++nd[s, c]] = says[id]; used[id] = 1 }
        det[s, c, ++nd[s, c]] = x
        ch[s, c, ++nc[s, c]] = "Keep the check"; ch[s, c, ++nc[s, c]] = "Remove it"
      }
      if (src == "plain-changed") for (x in pc) if (!((s, x) in seen)) { printf "ViD face: refused — plain-changed names %s, which prd.sh --pause does not print (no sitting written)\n", x > "/dev/stderr"; exit 1 }
      # 0.26.10.29.6 (S4): one item a line changed since the last ratification, the line now, the line as it was below it
      if (src == "changed") for (k = 1; k <= nch; k++) {
        nw = chn[k]; wa = chw[k]; id = nw; if (id == "") id = wa; sub(/[[:space:]]*\|.*$/, "", id)
        if (!okid(id) || id !~ /-[0-9]/) id = "line-" k
        dup = 0; additem(s, id, (nw != "") ? nw : "This line is gone"); if (dup) { dup = 0; additem(s, "line-" k, (nw != "") ? nw : "This line is gone") }
        c = ni[s]; det[s, c, ++nd[s, c]] = (wa != "") ? "As you agreed it: " wa : "Not there when you agreed it"
      }
      if (ni[s] == 0) { isempty[s] = 1; why[s] = (src == "changed") ? (chwhy != "" ? chwhy : "nothing in the summary or the mechanisms differs since you agreed it") : "none at this pause" }
    }
    if (!draft) for (x in solo) { printf "ViD face: refused — line %d: alone names %s, which is no must-never-break question of this sitting (no sitting written)\n", solo[x], x > "/dev/stderr"; exit 1 }
    if (!draft && ("gaps" in skind)) for (k = 1; k <= pn["putoff"]; k++) { split(pl["putoff", k], f, " "); if (!(("gaps", f[1]) in seen)) { printf "ViD face: refused — %s, a question of the critic put off to the features, is no item of section \"gaps\" (no sitting written)\n", f[1] > "/dev/stderr"; exit 1 } }
    if (!draft && ("gaps" in skind)) for (k = 1; k <= pn["questions"]; k++) { split(pl["questions", k], f, " "); if (("gaps", f[1]) in seen) { printf "ViD face: refused — %s stands under \"What must never break\" already: it is asked there, not in section \"gaps\" (no sitting written)\n", f[1] > "/dev/stderr"; exit 1 } }
    for (x in says) if (!(x in used)) { printf "ViD face: refused — line %d: says names %s, which is no check this sitting shows ViD'"'"'s draft would remove (no sitting written)\n", saysat[x], x > "/dev/stderr"; exit 1 }
    # a recommendation is one of the choices of its question: one given alone becomes one
    for (i = 1; i <= ns; i++) { s = sid[i]; if (skind[s] != "questions" && skind[s] != "alone") continue
      for (k = 1; k <= ni[s]; k++) { if (irec[s, k] == "") continue; hit = 0; for (j = 1; j <= nc[s, k]; j++) if (ch[s, k, j] == irec[s, k]) hit = 1; if (!hit) ch[s, k, ++nc[s, k]] = irec[s, k] } }
    # 0.26.10.29.6 (S1, S2): a section'"'"'s own rules, and an answer that removes asked on its own
    for (i = 1; i <= ns; i++) { s = sid[i]
      for (k = 1; k <= ni[s]; k++) {
        if (!draft && srec[s] && !alone[s, k] && irec[s, k] == "" && !norec[s, k]) { printf "ViD face: refused — item %s of section \"%s\" has neither a recommendation nor recommend | none (no sitting written)\n", iid[s, k], s > "/dev/stderr"; exit 1 }
        if (!draft && sthen[s]) { hit = 0; for (j = 1; j <= nd[s, k]; j++) if (det[s, k, j] ~ /^Then: *[^ ]/) hit = 1
          if (!hit) { printf "ViD face: refused — item %s of section \"%s\" has no line `detail | Then: <what the tests make the product do>` (no sitting written)\n", iid[s, k], s > "/dev/stderr"; exit 1 } }
        if ((skind[s] == "list" || skind[s] == "objections") && !norec[s, k] && irec[s, k] != "") { j = matchact(s, k); if (j && acbang[s, j]) alone[s, k] = 1 }
        if (sfdet[s] != "") det[s, k, ++nd[s, k]] = sfdet[s]
      } }
    o = "{\"format\":" fmt ",\"sitting\":" js(S) ",\"stop\":" STOP ",\"session\":" js(sess) ",\"written\":" js(at) ",\"state\":\"" (draft ? "drafting" : "waiting") "\",\"ended\":\"\",\"title\":" js(stitle0) ",\"send\":" js(ssend) ",\"closing\":" js(sclose) ",\"ready\":" js(sready) ",\"sections\":["
    no = 0
    for (i = 1; i <= ns; i++) {
      s = sid[i]; if (draft && !(s in given)) continue
      o = o (no++ ? "," : "") "{\"id\":" js(s) ",\"kind\":" js(skind[s]) ",\"title\":" js(stitle[s]) ",\"source\":" js(ssrc[s] == "session" ? "session" : "vid") ",\"empty\":" ((s in isempty) ? "true" : "false") ",\"why\":" js((s in isempty) ? (swhy[s] != "" ? swhy[s] : why[s]) : "") ",\"acts\":["
      for (j = 1; j <= nac[s]; j++) o = o (j > 1 ? "," : "") "{\"id\":" js(acid[s, j]) ",\"label\":" js(aclab[s, j]) ",\"words\":" (acwd[s, j] ? "true" : "false") "}"
      o = o "],\"items\":["
      for (k = 1; k <= ni[s]; k++) {
        pv = preset(s, k)
        o = o (k > 1 ? "," : "") "{\"id\":" js(iid[s, k]) ",\"text\":" js(itx[s, k]) ",\"detail\":["
        for (j = 1; j <= nd[s, k]; j++) o = o (j > 1 ? "," : "") js(det[s, k, j])
        o = o "],\"recommend\":" js(irec[s, k]) ",\"choices\":["
        for (j = 1; j <= nc[s, k]; j++) o = o (j > 1 ? "," : "") js(ch[s, k, j])
        o = o "],\"value\":" js(ival[s, k]) ",\"preset\":" js(pv) ",\"presetBy\":" js(pby) ",\"alone\":" (alone[s, k] ? "true" : "false") ",\"norecommend\":" (norec[s, k] ? "true" : "false") ",\"about\":" js(iabout[s, k]) ",\"look\":" js(ilook[s, k]) "}"
      }
      o = o "]}"
    }
    print o "]}"
    if (notice != "") print notice > (W "/notice")
  }' "$W/table" "$W/since" "$W/pause" "$W/score" "$W/changed" "$W/ov" "$W/lines" > "$W/sitting.json" || exit 1
  mkdir -p "$F"
  mv -f "$W/sitting.json" "$F/.sitting.$$"
  mv -f "$F/.sitting.$$" "$F/sitting.json"
  if [ "$DRAFT" = 0 ] && is_yes "$S"; then echo "$S" >> "$F/put"; [ -z "$LATE" ] || echo "$LATE" >> "$F/late"
    [ "$S" != stages ] || grep '^plan ' "$TOP/.vid/pages/cuts-tests" > "$F/plans" 2>/dev/null || :; fi   # the plans as they are shown now: a page made anew changes nothing in what the yes covers
  echo "ViD face: $S $([ "$DRAFT" = 1 ] && echo drafted || echo written) ($(grep -o '"id":"[^"]*","text"' "$F/sitting.json" | wc -l | tr -d ' ') items)" >&2
  # 0.26.10.29.6 (S7): one line, which lines hold an id or one of ViD's own words; the sitting stands
  [ ! -s "$W/notice" ] || say "plain words — $(cat "$W/notice") hold an id or one of ViD's own words: rewrite them in plain words before you ask (the sitting is written)"
  case ${_so:-} in *[1-9]*) say "give this line in the chat too, word for word: Still open: $_so" ;; esac   # REVIEW-END: a panel or a page alone is not always seen
  [ "$DRAFT" = 1 ] || rm -f "$F/wait"   # usability (P6): a sitting written ends the wait; a draft does not
  standing
  [ "$DRAFT" = 1 ] || { pages_for "$STOP"; sitting_page; }
  [ "$DRAFT" = 1 ] || copy_says write "$S" "$IN"
  [ -z "$FIRST" ] || steps "own:$S" 1 quiet
}

# usability (P9): with the sitting in place and the standing recomputed, the pages due at its stop, where pages.sh is
# beside this script; its lines go to the session unchanged, and the standing is recomputed once more so a page it made
# is in it. A failure of that script changes nothing of the sitting.
pages_for() {
  [ -f "$D/pages.sh" ] || return 0
  # recomputed whatever its exit: a page it made before failing is in the standing too
  if (cd "$TOP" && sh "$D/pages.sh" for "$1"); then :; else say "the pages script failed (exit $?): the sitting stands, a page it did not make is missing"; fi
  standing
  return 0
}

# SPEC-ON-CODEX R11: in Codex, which has no panel, the sitting and the map as one page, .vid/face/page.html, from the plugin's
# templates/SITTING.html. A `<` in the data is written \u003c, so no words of anybody's can end the data and become markup
sitting_page() {
  _h=$D/../templates/SITTING.html; [ "${vid_tool:-}" = codex ] && [ -f "$_h" ] && [ -f "$F/sitting.json" ] && [ -f "$F/standing.json" ] || return 0
  awk -v a="$F/sitting.json" -v b="$F/standing.json" 'function put(f,   l) { while ((getline l < f) > 0) { gsub(/</, "\\u003c", l); print l } close(f) }
    $0 == "@SITTING@" { put(a); next } $0 == "@STANDING@" { put(b); next } { print }' "$_h" > "$F/.page.$$" && mv -f "$F/.page.$$" "$F/page.html" || { rm -f "$F/.page.$$"; return 0; }
  echo "the sitting's page: $F/page.html"; }

# PA3-FIXES R5: in an open init the project's own copy has neither the page's template nor the skills beside it: an old page goes, since it
# shows another sitting, and the plugin's calls are named: copy_says write|end <sitting> [<lines file>]
copy_says() { [ ! -f "$D/../skills/vid-create-prd/SKILL.md" ] && in_init || return 0
  rm -f "$F/page.html"; _i=${3:--}; [ "$_i" != - ] || _i='<file>'
  _n="\`face.sh steps $2\`"; [ "$1" = end ] || _n="\`face.sh write $2 $_i\`, then \`face.sh steps own:$2\`"
  say "this is the project's copy, which makes no page and prints no steps. Run the plugin's: $_n"; }

# usability (P9): the sitting that waits (P4's rule: at the current stop or a later one), for the book: its name, stop
# and title, then one line an item, its id and its words; nothing when none waits
waiting() {
  [ -f "$F/sitting.json" ] && grep -q '"state":"waiting"' "$F/sitting.json" || return 0
  # a read: the current stop computed afresh and printed, nothing under .vid/ written or removed
  cur=$(current_stop)
  sit=$(sed -n 's/.*"sitting":"\([a-z0-9-]*\)".*/\1/p' "$F/sitting.json" | head -1)
  [ -z "$sit" ] || [ ! -f "$D/inventory.sh" ] || RD=$(cd "$TOP" && sh "$D/inventory.sh" lens --ready "$sit" 2> /dev/null) || return 0   # SPEC-DEPTH
  # REVIEW-END: nor one whose count of the tests changed after their last reading is not today's
  case $sit in tests|product) [ "$(grep -oE '[0-9]+ tests? changed after (its|their) last check, and not checked again' "$F/sitting.json" | sed -n 1p)" = "$(late "${RD:-}")" ] || return 0 ;; esac
  sst=$(stop_of "$sit")
  [ -n "$sst" ] && [ -n "$cur" ] && { [ "$cur" -le "$sst" ] || late_yes "$sit"; } || return 0
  printf '%s\t%s\t%s\n' "$sit" "$sst" "$(sed -n 's/.*"title":"\([^"]*\)","send".*/\1/p' "$F/sitting.json" | head -1)"
  grep -oE '"id":"[^"]*","text":"([^"\\]|\\.)*"' "$F/sitting.json" | awk '{
    id = $0; sub(/^"id":"/, "", id); sub(/",".*$/, "", id)
    t = $0; sub(/^"id":"[^"]*","text":"/, "", t); sub(/"$/, "", t)
    o = ""; while ((i = index(t, "\\")) > 0) { c = substr(t, i + 1, 1); o = o substr(t, 1, i - 1) (c == "t" ? " " : c); t = substr(t, i + 2) }
    print id "\t" o t }'
}

agree() { printf '%s\t%s, agreed %s\n' "$(stop_of "$S")" "$1" "$(LC_ALL=C date -u '+%d %b' | sed 's/^0//')" >> "$F/agreed"; }
# _hd: the yes stands already; _st: how the sitting stands on disk
# pick [<folder> ["<the owner's words>"]] (YES-ASKED): the plan the yes covers, or with no folder all that were shown, into agreed in the place of the one before; refused where the folder holds another than was shown
pick() {
  [ -f "$D/readings.sh" ] || return 0
  _on=''; [ "$_st" != waiting ] || _on=1; [ -n "$_on" ] || [ -z "$_hd" ] || [ $# -gt 0 ] || return 0
  _sh=$({ [ -n "$_on" ] || grep '^plan ' "$F/agreed"; cat "$F/plans"; } 2>/dev/null || :); _pl=$_sh
  _nx='Next: pages.sh cuts again, write stages, ask, end your turn'
  if [ $# -gt 0 ]; then
    _fo=$(cd "$1" 2>/dev/null && pwd -P) || die "there is no folder $1. Next: this call with the folder of the plan the owner picked, one of those shown: $(printf '%s\n' "$_sh" | sed 's/^plan //; s/	.*//' | paste -s -d ' ' -)"
    if [ $# -gt 1 ]; then _pl=$(cd "$TOP" && sh "$D/readings.sh" plan "$_fo") || die "no plan of stages can be read in $1"; _pl="plan $_fo	$_pl"
      [ -n "$_on" ] || [ -z "$_hd" ] || agree 'The stages: changed as you asked'
    elif [ -n "$_sh" ]; then
      _pl=$(printf '%s\n' "$_sh" | FO="plan $_fo" awk -F'\t' '$1 == ENVIRON["FO"] { print; exit }'); _by="Where the owner's own words asked for exactly this: face.sh end stages $1 \"<those words>\""
      [ -n "$_pl" ] || die "the plan in $1 is none of those you showed: $(printf '%s\n' "$_sh" | sed 's/^plan //; s/	.*//' | paste -s -d ' ' -). $_nx. $_by"
      _pr=0; _mv=$(cd "$TOP" && printf '%s\n' "$_pl" | sh "$D/readings.sh" plan "$_fo" against 2>/dev/null) || _pr=$?; [ "$_pr" != 1 ] || die "this is not the plan you showed: $_mv. $_nx. $_by"
    fi; fi
  { grep -v '^plan ' "$F/agreed" 2>/dev/null || :; [ -z "$_pl" ] || printf '%s\n' "$_pl"; } > "$F/.agreed.$$"; mv -f "$F/.agreed.$$" "$F/agreed"
}
end_sitting() {
  S=$1; shift; [ -n "$(stop_of "$S")" ] || die "'$S' is not a sitting ($(sittings))"
  if is_yes "$S"; then _hd=''; ! has_yes "$S" || _hd=1
    _st=$(sed -n "s/.*\"sitting\":\"$S\".*\"state\":\"\([a-z]*\)\",\"ended.*/\1/p" "$F/sitting.json" 2>/dev/null || :)
    if [ -z "$_hd" ] && { [ "$_st" = drafting ] || { [ -z "$_st" ] && ! grep -qx "$S" "$F/put" 2>/dev/null; }; }; then
      die "$S was never put to the owner, so there is no yes to it. Next: face.sh write $S <file>, ask in the chat, end your turn; after the answer, this call again"; fi
    [ "$S" != stages ] || pick "$@"
    if [ -n "$_hd" ] && [ $# -gt 1 ] && [ "$_st" != waiting ]; then say "the plan agreed is now the one in $1"; standing; return 0; fi
    # put to the owner, and another sitting written before this end: the yes is kept all the same
    if [ -z "$_hd$_st" ]; then agree "$(table | awk -F'\t' -v s="$S" '$1 == "sitting" && $2 == s { print $4 }'): your yes"; say "$S ended"; standing; return 0; fi; fi
  # 0.26.10.29.6 (S1): a sitting not written (its stop passed, or another on disk) has nothing to end: said, nothing changed
  if [ ! -f "$F/sitting.json" ] || ! grep -q "\"sitting\":\"$S\"" "$F/sitting.json"; then
    say "$S was not written (no sitting, or another one, is on disk): nothing to end, nothing changed"
    return 0
  fi
  # 0.26.10.29.6 (S1): at a stop the map has left (a later stop done) an end changes nothing: the sitting, the agreed
  # lines and the marks stay. A pause's own ratification marks only its own stop, so its end still ends it
  if ! again "$S" && standing_json 2>/dev/null | awk -v st="$(stop_of "$S")" '{ while (match($0, /"n":[0-9]+,"name":"[^"]*","state":"done"/)) { x = substr($0, RSTART + 4, RLENGTH); sub(/,.*/, "", x); if (x + 0 > st + 0) f = 1; $0 = substr($0, RSTART + RLENGTH) } } END { exit !f }'; then
    say "$S is for stop $(stop_of "$S"), which the map has passed: nothing ended, nothing changed"
    return 0
  fi
  if grep -q '"state":"waiting"' "$F/sitting.json"; then
    sed "s/\"state\":\"waiting\",\"ended\":\"\"/\"state\":\"ended\",\"ended\":\"$(now)\"/" "$F/sitting.json" > "$F/.sitting.$$"
    mv -f "$F/.sitting.$$" "$F/sitting.json"
    echo "ViD face: $S ended" >&2
    # usability (P11): what was agreed, from the sitting itself: its title, its items, the day it ended
    n=$(grep -o '"id":"[^"]*","text"' "$F/sitting.json" | wc -l | tr -d ' ')
    t=$(sed -n 's/.*"title":"\([^"]*\)","send".*/\1/p' "$F/sitting.json" | head -1)
    agree "$t: $n $([ "$n" = 1 ] && echo item || echo items)"
  fi
  rm -f "$F/wait"   # usability (P6): a sitting ended ends the wait
  standing
  pages_for "$(stop_of "$S")"   # usability (P9): no page keeps saying the sitting waits
  sitting_page
}

[ $# -ge 1 ] || usage
if [ "$1" = steps ]; then [ $# -ge 2 ] && [ $# -le 3 ] || usage; steps "$2" "${3:-1}"; exit 0; fi   # needs no .vid/ and no sitting
if [ ! -d "$TOP/.vid" ]; then say "no .vid/ in $TOP: not a ViD project, so no sitting is written (the chat goes on as before)"; exit 0; fi
# usability (P9): waiting is a read; FB-3 D2: on, now and stop make the folder only when they write
case "$1 ${2:-}" in 'waiting '*|'current '*|'wait on'|'wait now'|'wait stop') ;; *) mkdir -p "$F" ;; esac
case $1 in write|draft|end|waiting) aside 2> /dev/null || : ;; esac
case "$1 ${2:-}" in 'write settings'|'draft settings'|'end settings') say 'init asks no settings of this computer any more: building asks them when it starts; nothing is written, go on'
  [ "$1" != end ] || steps consolidation 1 quiet; exit 0 ;; esac
case $1 in
  write) [ $# -ge 2 ] && [ $# -le 3 ] || usage; write_sitting "$2" "${3:--}" ;;
  draft) [ $# -ge 2 ] && [ $# -le 3 ] || usage; DRAFT=1; write_sitting "$2" "${3:--}" ;;
  end) [ $# -eq 2 ] || { [ $# -ge 3 ] && [ $# -le 4 ] && [ "$2" = stages ] && [ -n "$3" ] && [ "${4-x}" != '' ]; } || usage; shift; end_sitting "$@"; set -- end "$@"
    if [ "$2" = design-approval ] && redrawn; then echo 'steps: the corrected design is approved: go on where the correction came from'; else steps "$2" 1 quiet; fi
    copy_says end "$2" ;;   # SPEC-ON-CODEX R6: also where nothing was ended
  wait) shift; wait_parts "$@" ;;
  waiting) [ $# -eq 1 ] || usage; waiting ;;
  # INIT-PHASES R3: the stop the work is at, 1 to 9, or 10 with all of them done; a read, as waiting is
  current) [ $# -eq 1 ] || usage; current_stop ;;
  standing) [ $# -eq 1 ] || usage; standing; cat "$F/standing.json" ;;
  *) usage ;;
esac
exit
