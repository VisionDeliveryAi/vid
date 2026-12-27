#!/bin/sh
# Purpose: ViD's ticket writer, TW (v0.26.10.12.3 R1, R3–R5, R7, R8) — the ratified plan made
# into tickets of product text, develop's builder brief part by part (§1.1). Run at the top of ViD's repository; it
# calls no outside service (checks/github.sh posts what it writes). Everything quoted is read at the commit the team has, lib.sh's
# applied (GM-4 F8): ViD's HEAD, the spec export's commit; GM-2 T1: in GitHub manual, the applied commit (.vid/tw/applied), as the export reads it. Its records: .vid/tw/settings (repo:, spec-repo:, labels-prefix:, open-tickets:), .vid/tw/handed
# (what later roles hand in, each line ending `| stand-in: <who>` until their stages: `engines <primary> <other>…`,
# `engine-split <row>`, `closed <step>`, `row <id> <state> [fault-proven]`, `fix <row> [<row> …] | <reason> | <links>`, `lesson
# <ids> | <words>`, `reached <row> <REQ|INV id> [<the landing>]`, `candidate <stage>`), .vid/tw/log (github.sh's), .vid/tw/named (name's, 0.26.10.29.5), .vid/tw/out/.
#   gate      exit 0 only when planner.sh ratified exits 0, the newest publish-approved event's words are the newest
#             ratification's, the settings name repo:, spec-repo: (another repository; FB-3 B2: not with layout: one in GitHub manual), labels-prefix: (empty counts)
#             and, when set, an open-tickets: of 1 or more, and no exported or quoted file has an uncommitted change;
#             else one line per thing missing, exit 1. GM-2 T1: in GitHub manual no publish-approved event is asked, nor (SC-5) when
#             the newest ratification is a re-ratification (reratify's base= and to=: it carries the owner's yes to its landing), and
#             the uncommitted-change check covers PLAN.md and the issue form (issue-form:) alone
#   write note <n>   (FP-P3 R3, GitHub auto) the note of open ticket n, note_ below: one comment, posted by github.sh tw-act note <n>
#   write skeleton | step <S> | fix <key|row> | reached | amend <n>   the gate first; then the ticket into
#             .vid/tw/out/<kind>-<arg>.md, its path printed, and <file>.meta (its log line's fields, then `inputs at=<commit>
#             hand=<cksum>`, the commit its quotes were read at and .vid/tw/handed's cksum, then `sent <row> <hash>` per row) for
#             github.sh tw-post; then the check. A step ticket holds the started step's rows less
#             known limits, rows in an open ticket and rows sent unchanged; a fix ticket one unpublished fix line,
#             by its key or the oldest holding the row, its rows less known limits, in the step of the close it names
#             (`close #<n> of <S>`, `unmet #<n> of <S>`), else the first row's own started step (v0.26.10.25.4 R1, R2); `reached` the rows a ruling reached, in a ticket of their own;
#             `amend <n>` open ticket n again, its rows as the plan now holds them, naming the plan change or export.
#             Every new ticket carries the rows of rulings no ticket has listed (a ruling is a handed reached line, so a
#             row a later ruling reaches goes out again). 0.26.11.1.2 (R5): the retired state is cut; a handed `row <id> retired`
#             is out of form, and a row the owner no longer wants is ruled a known limit.
#             v0.26.10.25.5 (R4): an id landed (.vid/decide/landed) after a ticket was published is never added to it, and an amendment
#             drops it, but a disputed criterion the owner loosened, restated in its open ticket (lib.sh landf); a started step's landed rows owe a step ticket of their own, the skeleton's step too; a reached line is known
#             by its row, item and landing, so a second change reaches the row again. 0.26.10.28.10 (R1): they are owed once the
#             step has no open ticket, on main as it then is, never beside one; and a step ticket after the step's first, merged, is
#             a follow-up: `- follows: #<n>` in its header (n its newest earlier ticket), "Follow-up ticket" its title, and no T5 in
#             its asks, as a step has one grade, at its first ticket's first head (the stage's grade reads the rest).
#             FB-3 A1.7: in GitHub manual the roles and the asks are the team's own: no grader, no second reviewer, no T5; a red run and a break are read if
#             the team makes one; the tests pass in its own results at the commit of main it asks about. Both sections stay outside
#             the hash, so a ticket published with the older words owes no amendment for them; the check asks for the mode's own
#             Every ticket's Further reading (§1.1 §8) names the spec repository (GM-4 K13: with layout: one in GitHub manual, the
#             folder of the code repository, and the open folder pull request, to merge first), then each file of its export by path
#   write task <key> [--to <token|->]   a task ticket (the DevAgent communication design §4.2): the work .vid/tw/tasks/<key>.md (`<key>` t<j>)
#             orders, work that needs a commit and that no row asks for. The file: `task: <line>`, `serves: #<n>|stage <N>|none`, then, when they
#             hold, `tooling: yes` and `adopts: #<p>`; `why:` with its lines quoted (`> `); `done when:` with a `- ` line each. Written into
#             .vid/tw/out/task-<key>.md: its done-when lines are its rows, TASK-<j>-<i>; its regression rows every row the handed record holds
#             accepted, less the deploy-owed rows and the known limits. Its gate is the settings alone (`gate task`): neither the plan's
#             ratification nor the publish-approved event is asked. It is no plan step: due owes it nothing, and opn, the open tickets every
#             step-keyed reader here asks, leaves it out. `write amend <n>` writes an open one again from its file, refused when that did not change
#   words <file>   the words of a message (checks/tell.sh): exit 1, one line per refusal, by check's own shapes; a quoted line (`> `) may name a path
#   check <file>   exit 1, one line per refusal (`line <k>: <shape> — <word>`, or `item: …`): an item of the kind
#             missing, empty or out of order; a part over 60,000 bytes; outside the quoted lines (`> ` in Read this first, The step,
#             Rows, Requirements, Decisions, Rules, Laws, Non-goals, Faulted rows, Rows a ruling reached, Grading
#             checklist, Golden sets, The stack and hosting, Further reading) code or a test (a backtick or { } < > $ \
#             =, but a = by itself where PRD.md or INVENTORY.md names it as a key: slashw), a file path (a word with a / outside a web address that is not the product's own: a word of a ratified line the
#             ticket quotes, of PRD.md or of INVENTORY.md at HEAD; a lowercase word.ext), a runner command (a word starting - or
#             -- and a letter); within them, a step's name: and the free text of PL's own rows (origin: plan) are
#             checked too, and Further reading may quote only a path of the export the header names (.vid/spec.git).
#             v0.26.10.12.3.1: an `owed: prerequisite` note in a row line; anywhere
#             but the header (the title too), a pointer into ViD's
#             records (a .vid/ path, a path into ViD's checks/, an artifact link or id) or a path of the machine ViD runs on; in a quoted decision or an answer of Requirements, one of
#             the three forms the writer rewrites (owner chose "…", owner: "…", A: "…"; ); anywhere, profanity. The writer
#             drops the note, writes "(ViD's records)" for a pointer, and rewrites those three forms; other quotes stay.
#   parts <file> <issue> <dir>   the ticket as one issue's body and comments, each at most 60,000 bytes, its sections
#             whole where they fit (ticket.sh's packer), each part's first line naming it; their paths printed
#   GM-2 T5: `write amend <n> [--cause "<line>"]` (GM-4 K1: in either mode) names the move's own cause (the team change answered, or the
#             owner's amendment by default), never one read from the ticket's plan= hash; its `tell` lines name each test added,
#             restated (its quote changed since it was sent) or taken out (at the owner's word, and where it went). A ticket taken
#             over with no `sent` line has them rebuilt first: a row whose quote in the recorded writing matches the applied line, cut
#             as next.sh differ cuts it, reads as sent at the applied line's hash; one that differs, as restated
#   due       what the round owes, one line each: `withdraw <n> [decision=<D> what=<w>]` (its step left the plan, by
#             that newest change of its rows), `amend <n>` (rewritten, its rows or quoted text differ; FP-P3 R3, GitHub auto: its rows,
#             a row's line as sent, the rows a ruling reached, or a named decision not in full; `note <n>` for any other change to the
#             quoted text, against its newest published, amended or noted line), then `new
#             skeleton|step <S>` (a started step with no ticket, or its rows changed after its tickets closed), `new fix
#             <key>` for a fix line with a row no known limit, and `new reached` when nothing else is new. A fix line's key
#             is a hash of its text less its stand-in label, never its place in the record (v0.26.10.25.4 R2)
#             GM-2 T5, T6: in GitHub manual an amendment is owed only when the plan's rows for the ticket differ from its log
#             line's rows (a difference in quoted text alone owes none), and a ticket that lost more than half its rows is amended,
#             never withdrawn for it; a withdrawal stays owed for a ticket whose step left the plan or that would hold no row
#   topup <added> <tests>   (GM-2 T6) the size flag, the one rule the listing and the amendment read: printed, exit 0, when more
#             than 5 tests are added, or more than a fifth of the <tests> a ticket held at its last writing; else nothing
#   fresh <file> [<n>]   exit 1, one line per thing moved since the file was written (github.sh tw-post asks it first):
#             the plan's recorded hash, the newest export, the commit its quotes are read at, .vid/tw/handed, or its ticket work
#             (new, or the amendment of #n) not owed now; BL-B1 R6:
#             with <n>, what is owed read for ticket n alone
#   pending   (v0.26.10.26.7, R9) the reached rows of rulings no open ticket holds yet, `<row> <step>` a line (`-` in no step)
#   where <n>  (0.26.10.29.2, R3, R11) where each row of ticket n went, `- <row> (<promise>): <where>` a line, for its withdrawal's comment
#   cause <n>  (0.26.10.29.2, R11) the `Cause:` lines an amendment of ticket n would name, for a withdrawal no plan change made
#   handovers [<n>…]  (0.26.10.29.2, R3) the handovers what due owes will make, `<n> TAB w|a TAB <rows>` a line, for github.sh tw-handovers;
#             BL-B1 R6 (F-54): with tickets named, computed for those and for each open ticket holding a row one of them gains alone
#   0.26.10.29.2 (R3): a ticket holding a row a plan change took out of an earlier ticket (withdrawn, or amended while its pull request was
#             open) names that ticket in its header, `- earlier work: ticket #<n>[, pull request #<p>]`, on every kind; asks and title stay
#   name <step> <D-id,…>   (0.26.10.29.5, DP-1 R5) RM names decisions for every ticket of a step, its fix tickets included: `<step> <ids>`
#             appended to .vid/tw/named, an unknown step or id refused before anything is written; each such ticket's Decisions section
#             joins them whatever their label and always keeps them, as brief.sh's --decisions ids, a decision about ViD's own settings
#             apart; the section is in the hash (qhash), so a name for a step with an open ticket makes due owe its amendment
#   GM-3 U4, in GitHub manual: a ticket's own commit is the applied commit in force when its newest writing was recorded (its log
#             line's at=, read in .vid/tw/applied.log: the newest line set at or before it, else the first, else the applied commit).
#             due also owes `amend <n>` for an open ticket when, between its own commit and the applied commit, inventory.sh impact
#             sorts one of its rows reset or reached, or the inventory no longer holds one (retired). BL-B1 R4: text
#             the ticket only quotes never owes one; it is refreshed the next time the ticket is amended for one of these, or for its
#             rows (GM-2 T6), as an amendment is written at the applied commit. A retired test stays listed in its ticket's Rows, marked retired, leaves its rows= for a
#             `retired=` field of the meta and log line, and the notice names it `- retired:`; a reached one `- reached:`. A test landed
#             after a ticket was published stays in it (no landed id leaves it). A step whose tickets are
#             closed owes `new step <S>`, a follow-up holding exactly the rows impact sorts reset or reached since the own commit
#             of the closed ticket that last held each and no open ticket holds, beside an open ticket of the step too, and, once none of
#             the step's tickets is open, the rows no ticket of it ever held (one that waited for the owner, one a plan change added or moved in), never the
#             step's others, the skeleton's step included (`write skeleton` or `write step <S>` writes it, a step ticket). A ticket left
#             with only retired tests, once amended, owes `withdraw <n> retired=<ids>`, the owner's move.
#   due --why   (GM-4 F7: one due rule set, its reasons printed by due itself, no subcommand of their own) due's lines, then, in
#             GitHub manual alone (GM M5: a landed test kept in its ticket, restated), what the rules above owe since each ticket's
#             own commit: `why <n> reset|reached|retired <row>` for each open ticket n (BL-B1 R4: no `writing` line), `followup <step>
#             <rows,>` for each step owed a follow-up; in GitHub auto, due's lines alone. Read at VID_WRITER_AT when set, so the
#             analysis sees what the apply will owe at its target, and with VID_WRITER_CLOSED (ticket numbers, space-separated: those
#             the call's read shows closed) read as no longer open
# Call-cost part 6 (§4.3): due (with --why or not, under the VID_ variables it runs with) is a part of the call (lib.sh dpart): worked
# out at most once between two writes of the call, in one pass over the open tickets, and read from the call's folder by every site
# that asks it in the call (next.sh triggers, github.sh, team-change.sh, close-step.sh, round.sh, replan.sh); with no call's folder,
# worked out at each run. BL2-2's keep (its prd, due and owed parts) is cut: the effective PRD is the spec model's (lib.sh model)
# Usage: sh checks/writer.sh gate [task] | write skeleton|step <S>|fix <row>|reached|task <key> [--to <token|->]|amend <n> [--cause "<line>"]|note <n> | topup <added> <tests> | check <file> | parts <f> <n> <dir> | due [--why] | pending | fresh <file> [<n>] | where <n> | cause <n> | handovers [<n>…] | name <step> <D-id,…> | inputs <step> [--hash] | ptr
# serves: tickets (0.26.10.28.4, M9)
set -eu
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
T=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$T"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "writer.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
die() { echo "ViD writer: $*" >&2; exit 2; }
ref() { echo "ViD writer: refused — $*" >&2; exit 1; }
LOG=.vid/tw/log; HAND=.vid/tw/handed; OUT=.vid/tw/out; SET=.vid/tw/settings; LIM=60000
TR=$RNG' function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }'   # rng, the row-range expander, from lib.sh (0.26.10.28.4)
WHOLE='function has(s, id,   p, q, b, a) { q = s; while ((p = index(q, id)) > 0) { b = (p > 1) ? substr(q, p - 1, 1) : ""; a = substr(q, p + length(id), 1); if (b !~ /[A-Za-z0-9_-]/ && a !~ /[A-Za-z0-9_-]/) return 1; q = substr(q, p + 1) } return 0 }'
KV='function kv(k,   i) { for (i = 2; i <= NF; i++) if (index($i, k "=") == 1) return substr($i, length(k) + 2); return "" }'
# FP-P3 R1, R2: CUT, cut(s), a line's first 120 characters cut at a word end, "…" when cut: an index line's words
CUT='function cut(s,   t, k) { if (length(s) <= 120) return s; t = substr(s, 1, 120); if (substr(s, 121, 1) != " ") { for (k = 120; k > 0 && substr(t, k, 1) != " "; k--); if (k > 0) t = substr(t, 1, k - 1) }
    sub(/[ \t]+$/, "", t); return t "…" }'
# A1 (Amendment 1): ptr, a pointer into ViD's records (an artifact id holds a digit; v0.26.10.24.2: a word that begins
# checks/ and names a file or a deeper path, never a path within a product's own src/checks/, nor the words health checks/alarms; a path of this machine, lib.sh's MPF; unptr writes each as "(ViD's
# records)", a path as "(a path on our machine)"); isr, a ruling line — a quoted decision, or an answer in Requirements, AMENDED or not; unq, its three
# rewrites and nothing else (owner chose "…" one or more, owner: "…", an answer's own A: "…"; ), check refusing any
# left (rw, a whole-word rewrite); prof, a word of lib.sh's list (PROF, which the spec export blanks by too)
# GM-4 F10: PTRF, ptr and unptr alone, printed by `writer.sh ptr` for another script's awk program (as lib.sh's PROF is), so the rule is written once
PTRF=$MPF'
  function ptr(l,   n, w, i, a, x) { if (match(l, /(https?:\/\/)?claude\.ai\/[^ \t)]*artifact\/[A-Za-z0-9_-]+/) || match(l, /[^ \t"(),;]*\.vid\/[^ \t"(),;]*/)) return substr(l, RSTART, RLENGTH)
    if (match(l, /(^|[^A-Za-z0-9_.\/-])(\.\/)?checks\/[A-Za-z0-9_.-]+(\/|\.[a-z])[A-Za-z0-9_.\/-]*/)) { x = substr(l, RSTART, RLENGTH); sub(/^[^A-Za-z0-9_.\/-]/, "", x); sub(/\.$/, "", x); return x }
    n = split(l, w, /[ \t]+/); for (i = 1; i < n; i++) { a = w[i]; sub(/^[^A-Za-z]+/, "", a); sub(/[^A-Za-z]+$/, "", a); x = w[i + 1]; sub(/^[^A-Za-z0-9_-]+/, "", x); sub(/[^A-Za-z0-9_-]+$/, "", x)
      if (tolower(a) ~ /^artifacts?$/ && x ~ /^[A-Za-z0-9_-]+$/ && x ~ /[0-9]/ && length(x) >= 16 && match(l, a "[^A-Za-z0-9_ \t-]*[ \t]+[^A-Za-z0-9_ \t-]*" x)) return substr(l, RSTART, RLENGTH) } return mpath(l) }
  function unptr(l,   p, i) { while ((p = ptr(l)) != "") { i = index(l, p); l = substr(l, 1, i - 1) ((p !~ /\.vid\// && p == mpath(p)) ? "(a path on our machine)" : "(ViD\047s records)") substr(l, i + length(p)) } return l }'
A1=$PTRF'
  function isr(s, l) { return l ~ /^>/ && (s == "Decisions" || s == "Read this first" || (s == "Requirements" && l ~ /^> *A-[0-9]+([ \t]+AMENDED)?[ \t]*[|]/)) }
  function rw(l, re, s,   r, b) { r = ""; while (match(l, "(^|[^A-Za-z0-9_])" re)) { b = substr(l, RSTART, 1); if (b ~ /[A-Za-z0-9_]/) b = ""; r = r substr(l, 1, RSTART - 1) b s; l = substr(l, RSTART + RLENGTH) } return r l }
  function unq(l) { l = rw(l, "owner chose:? \"[^\"]*\"(,? (and )?\"[^\"]*\")*", "chosen by the owner"); l = rw(l, "owner: \"[^\"]*\"", "confirmed by the owner"); return rw(l, "A: (\"[^\"]*\"; )+", "A: ") }'"$PROF"   # 0.26.11.1.2 (R7): prof, lib.sh's word check, the one list
# SP: a plan's steps, `id name modules builds rows kind`, tab-separated, ranges expanded
SP=' /^[ \t]*step[ \t]/ { n = split($0, f, "|"); id = tr(f[1]); sub(/^step[ \t]+/, "", id); nm = ""; md = ""; bo = ""; rw = ""; kd = ""
      for (i = 2; i <= n; i++) { x = tr(f[i]); if (x ~ /^name:/) nm = tr(substr(x, 6)); else if (x ~ /^modules:/) md = tr(substr(x, 9)); else if (x ~ /^builds-on:/) bo = tr(substr(x, 11)); else if (x ~ /^rows:/) rw = substr(x, 6); else if (x ~ /^kind:/) kd = tr(substr(x, 6)) }
      gsub(/\t/, " ", rw); m = split(rw, t, /[ ,]+/); r = ""
      for (j = 1; j <= m; j++) { x = t[j]; if (x == "") continue; r = r " " rng(x) }
      print id "\t" nm "\t" md "\t" (bo == "-" ? "" : bo) "\t" substr(r, 2) "\t" kd }'
twhas() { grep -q "^$1:" "$SET" 2>/dev/null; }
# GM-2 T1: in GitHub manual everything quoted is read at the applied commit, so the owner's work in progress on the spec never
# shuts the gate: its uncommitted-change check covers PLAN.md and the issue form alone, both read at HEAD. GM-4 F7, F6: the gate's
# branch reads the setup: the issue form issue-form: names is checked in either mode
specpaths() { skey issue-form | grep . || true; if manual; then printf '%s\n' PLAN.md; return 0; fi   # GM-2 T1
  specfiles; }
gate() {   # gate task (the DevAgent communication design §4.3): the settings alone
  : > "$T/why"; if [ "${1:-}" != task ]; then
  sh "$HERE/planner.sh" ratified > "$T/rat" 2>&1 || echo "the plan is not ratified: $(sed 's/^planner: not ratified — //' "$T/rat" | head -n 1)" >> "$T/why"
  RW=$(tail -n 1 .vid/plan/ratified 2>/dev/null | sed -n 's/^ratified .* words=//p')
  AW=$(grep '^publish-approved ' .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/^publish-approved words="\(.*\)" at=[^ ]*$/\1/p')
  # GM-2 T1: in GitHub manual no publish-approved event is asked: each publish carries the owner's own words (T4)
  # SC-5: a re-ratification (its base= and to=) carries the owner's yes to its landing itself; the event is asked of a sitting's alone
  if manual || tail -n 1 .vid/plan/ratified 2>/dev/null | grep -qE '^ratified hash=[^ ]* plan=[^ ]* at=[^ ]* base=[^ ]* to=[^ ]* words='; then :
  elif [ -z "$AW" ]; then echo 'no publish-approved event: the owner has not given the go' >> "$T/why"
  elif [ "$AW" != "$RW" ]; then echo "the newest publish-approved event's words (\"$AW\") are not the newest ratification's (\"$RW\")" >> "$T/why"; fi; fi
  R=$(twkey repo); S=$(twkey spec-repo); L=$(twkey open-tickets)
  [ -n "$R" ] || echo "the settings name no repo: (the code repository; .vid/tw/settings)" >> "$T/why"
  if manual && [ "$(twkey layout)" = one ]; then :   # FB-3 B2, GM M15: the export is kept in the project
  elif [ -z "$S" ]; then echo "the settings name no spec-repo: (the spec repository; .vid/tw/settings)" >> "$T/why"
  elif [ "$S" = "$R" ]; then echo "spec-repo: names the code repository $R; the spec repository is another" >> "$T/why"; fi
  twhas labels-prefix || echo "the settings have no labels-prefix: line (an empty one counts)" >> "$T/why"
  if twhas open-tickets; then case "$L" in ''|0*|*[!0-9]*) echo "open-tickets: '$L' is not a whole number of 1 or more" >> "$T/why" ;; esac; fi
  [ "${1:-}" != task ] || { [ ! -s "$T/why" ]; return; }
  specpaths > "$T/sp"; git status --porcelain -- $(cat "$T/sp") 2>/dev/null | cut -c4- | sed 's/$/ has an uncommitted change/' >> "$T/why"
  [ ! -s "$T/why" ]; }

# load: at ViD's HEAD — $T/inv (the inventory's block lines, as brief.sh reads them), $T/eff (prd.sh --effective),
# $T/prd, $T/dec (DECISIONS.md's decision lines), $T/arch; $T/rows (planner.sh rows); PH and PF (the plan's recorded
# hash, read from the plan-change event's own hash= field, and its kept file); $T/steps (`id name modules builds rows
# kind`, tab-separated, ranges expanded); $T/st (the handed records, tab-separated: eng, split, closed, rs <row> <state>
# <fp|->, fix <key> <rows,…> <why> <links>, lesson <ids> <words>, reached <row> <item> <line>); $T/lg (the log)
# GM-2 T1: AT, the commit every quote is read at, and AN, its name in a refusal: HEAD, or in GitHub manual the applied commit;
# GM-4 F8: load takes it from lib.sh's applied, the one reader of what the team has, in every mode
AT=HEAD; AN=HEAD
load() {
  [ -f PRD.md ] && [ -f INVENTORY.md ] || die "no PRD.md or INVENTORY.md here — run at the top of ViD's repository"
  AT=$(applied)
  # GM-3 U4: VID_WRITER_AT, the commit read in place of the applied one (what is owed there); GM-4 F7: in either mode,
  # as only a caller analysing an apply sets it
  AT=${VID_WRITER_AT:-$AT}
  if manual; then AN='the applied commit'; [ -n "$AT" ] && git cat-file -e "$AT^{commit}" 2>/dev/null || die "GitHub manual: .vid/tw/applied names no commit of this repository${AT:+ ($AT)}; /vid mode manual records the applied version the team has"; fi   # GM-2 T1
  [ -n "$AT" ] || die "no commit at $AN"
  git show "$AT:INVENTORY.md" > "$T/invf" 2>/dev/null || die "no INVENTORY.md at $AN"
  sed -n '/^```vid-inventory/,/^```$/p' "$T/invf" | sed '1d;$d' > "$T/inv"
  git show "$AT:PRD.md" > "$T/prd" 2>/dev/null || die "no PRD.md at $AN"
  model prd "$T/prd" > "$T/eff" 2>/dev/null || die "prd.sh --effective failed on PRD.md at $AN"   # call-cost part 5: lib.sh's model, kept by content
  ! grep -q '^### REQ-' "$T/eff" || die 'a legacy PRD (### REQ- blocks): ticket mode reads the enriched form'
  { git show "$AT:DECISIONS.md" 2>/dev/null || true; } | grep -E '^- \*\*D-[0-9]+\*\*' > "$T/dec" || true
  { git show "$AT:ARCHITECTURE.md" 2>/dev/null || true; } > "$T/arch"
  if [ -n "${VID_WRITER_AT:-}" ]; then set -- --at "$AT"; else set --; fi   # GM-4 F7: in either mode
  printf '%s\n' ${VID_WRITER_CLOSED:-} > "$T/vwc"   # GM-3 U4: the tickets the call's read shows closed, read as no longer open (GM-4 F7: in either mode)
  sh "$HERE/planner.sh" rows "$@" > "$T/rows0" 2>/dev/null || die 'planner.sh rows failed'; : > "$T/wait"
  awk -F'\t' -v W="$T/wait" '/^#/ { next } { print } $2 == "row" && $11 ~ /(^| · )test: owed:[ \t]*owner-decision/ { print $1 > W }' "$T/rows0" > "$T/rows"
  PH=$(grep '^plan-change ' .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p'); PF=.vid/plans/$PH.plan
  [ -n "$PH" ] && [ -f "$PF" ] || die 'no recorded plan (sh checks/plan.sh change create …)'
  awk "$TR$SP" "$PF" > "$T/steps"
  # FP-P3 R7.1: RO, set by inputs alone, which writes nothing: no folder made, no record touched, a missing one read as empty
  if [ -z "${RO:-}" ]; then mkdir -p .vid/tw "$OUT"; touch "$LOG" "$HAND"; fi; cat "$LOG" > "$T/lg" 2>/dev/null || : > "$T/lg"; HF=$HAND; [ -f "$HF" ] || HF=/dev/null
  # GM-3 U2: in GitHub manual a landing's reached line waits for the apply: taken in only once the applied commit holds that landing
  : > "$T/rwait"; if manual; then for _l in $(awk '$1 == "reached" && $4 ~ /^[0-9a-f]+$/ { print $4 }' "$HF" | sort -u); do git merge-base --is-ancestor "$_l" "$AT" 2>/dev/null || echo "$_l"; done > "$T/rwait"; fi
  # v0.26.10.27.3 (8.1b R2): the log with every ticket withdrawn closed-outside read as never published (its published, amended and
  # sent lines out), for what a step is owed; a plan change's withdrawal stays as it is
  # 0.26.10.29.2 (R11): and a step ticket withdrawn for a big change with its step kept (`kept=`), so the rows the step keeps go out again
  awk '$1 == "withdrawn" && ($3 == "decision=closed-outside" || / kept=/) { print $2 }' "$T/lg" | sort -u > "$T/cow"
  awk -v C="$T/cow" 'BEGIN { while ((getline l < C) > 0) W[l] = 1 } ($1 == "published" || $1 == "amended") && ($2 in W) { next } $1 == "sent" { for (i = 3; i <= NF; i++) if ($i ~ /^ticket=/ && (substr($i, 8) in W)) next } { print }' "$T/lg" > "$T/lgc"
  # wait: the rows that wait for the owner's answer, their test field `owed: owner-decision` (a limit nobody set yet, say), that no ticket ever
  # held: lim leaves them out of every ticket; answered, the field says so no more and each goes out as any row no ticket has held
  [ ! -s "$T/wait" ] || { awk -v LG="$T/lg" 'BEGIN { while ((getline l < LG) > 0) { n = split(l, w, " "); if (w[1] != "published" && w[1] != "amended") continue; for (i = 3; i <= n; i++) if (w[i] ~ /^rows=/) { m = split(substr(w[i], 6), a, ","); for (j = 1; j <= m; j++) H[a[j]] = 1 } } }
    !($1 in H)' "$T/wait" > "$T/wait0"; cat "$T/wait0" > "$T/wait"; }
  awk -v ST="$T/st" -v BAD="$T/badh" -v RW="$T/rwait" 'BEGIN { while ((getline x < RW) > 0) RWT[x] = 1 } { l = $0; if (l ~ /^[ \t]*(#|$)/) next
      if (l !~ /[|][ \t]*stand-in/) { print "line " FNR ": no stand-in label" > BAD; next }
      sub(/[ \t]*[|][ \t]*stand-in.*$/, "", l); n = split(l, w, " "); split(l, p, /[ \t]*[|][ \t]*/)
      if (w[1] == "engines" && n > 1) { e = l; sub(/^engines[ \t]+/, "", e); print "eng\t" e > ST }
      else if (w[1] == "engine-split" && n == 2) print "split\t" w[2] > ST
      else if (w[1] == "closed" && n == 2) print "closed\t" w[2] > ST
      else if (w[1] == "row" && w[3] ~ /^(accepted|accepted-by-ruling|owed|paid|failing|held|known-limit)$/) print "rs\t" w[2] "\t" w[3] "\t" (w[4] == "fault-proven" ? "fp" : "-") > ST
      else if (w[1] == "fix" && p[2] != "" && (rs = p[1]) ~ /^fix[ \t]+[A-Z]+-[0-9]/) { sub(/^fix[ \t]+/, "", rs); gsub(/[ \t]+/, ",", rs); print "fixr\t" l "\t" rs "\t" p[2] "\t" p[3] > ST }
      else if (w[1] == "lesson" && w[3] == "|" && p[2] != "") print "lesson\t" w[2] "\t" p[2] > ST
      else if (w[1] == "reached" && w[3] ~ /^[A-Z]+-[0-9]+$/) { if (!(w[4] in RWT)) print "reached\t" w[2] "\t" w[3] "\t" ((w[4] ~ /^[0-9a-f]+$/) ? w[2] ":" w[3] ":" w[4] : FNR) > ST }
      else if (w[1] != "candidate" && w[1] != "staged" && w[1] != "setup-hold" && w[1] != "stage-closed" && w[1] != "production") print "line " FNR ": out of form" > BAD }' "$HF"   # v0.26.10.26.2: staged and setup-hold too, plan.sh reads them
  touch "$T/st" "$T/badh"; [ ! -s "$T/badh" ] || ref ".vid/tw/handed: $(paste -sd ';' "$T/badh")"
  # R2: a fix line known by a hash of its text
  { grep -v '^fixr	' "$T/st" || true; awk -F'\t' '$1 == "fixr"' "$T/st" | while IFS='	' read -r _x l rs y z; do printf 'fix\t%s\t%s\t%s\t%s\n' "$(printf '%s' "$l" | cksum | cut -d' ' -f1)" "$rs" "$y" "$z"; done; } > "$T/st2"; cat "$T/st2" > "$T/st"
}
sv() { awk -F'\t' -v k="$1" '$1 == k { v = $2 } END { print v }' "$T/st"; }
state() { awk -F'\t' -v r="$1" '$1 == "rs" && $2 == r { v = $3 } END { print v }' "$T/st"; }
# GM-3 U4: in GitHub manual a step with a recorded publication counts as started too (a ticket the switch took over has no
# step-start event, and the switch is GitHub manual's alone); GitHub auto reads the step-start events alone, as today (GM-4 §1:
# a ticket published there with no admission, by hand, never makes its step owe a new ticket)
started() { grep "^step-start " .vid/metrics-events 2>/dev/null | grep -qF " step=$1 " && return 0
  manual && awk "$KV"' ($1 == "published" || $1 == "amended") && kv("step") == s { f = 1 } END { exit !f }' s="$1" "$T/lg" 2>/dev/null; }   # GM-3 U4: the switch's take-over, GitHub manual's alone
# the log: tk <n> — ticket n's newest published or amended line; opn — the open tickets: the newest sync's, and each
# published after it, less the withdrawn; rowsof <step> — every row any ticket of the step has held
tk() { awk -v n="$1" '($1 == "published" || $1 == "amended") && $2 == n { l = $0 } END { print l }' "$T/lg"; }
# a task (kind=task, the DevAgent communication design §4.3) is none of them: no plan step; opnt, the open tasks alone; istask <n>
istask() { grep -q "^published ${1:-x} kind=task " "$LOG" 2>/dev/null; }
opnt() { opn 1; }
opn() { awk -v TK="${1:-}" "$KV"' $1 == "sync" { split("", O); m = split(kv("open"), a, ","); for (i = 1; i <= m; i++) if (a[i] ~ /^[0-9]+$/) O[a[i]] = 1 }
    $1 == "published" { O[$2] = 1; if ($3 == "kind=task") K[$2] = 1 } $1 == "withdrawn" { W[$2] = 1 } END { for (t in O) if (!(t in W) && (t in K) == (TK != "")) print t }' "$T/lg" | sort -n | { if [ -n "${VID_WRITER_CLOSED:-}" ]; then grep -vxF -f "$T/vwc"; else cat; fi; } || :; }
# fld <line> <key>: the first <key>=<value> field's value of a space-separated line, a line of its own when there is one (call-cost
# part 6: the shell's own split, no program started; as `tr ' ' '\n' | sed -n "s/^<key>=//p" | head -n 1` gave it)
fld() { _fo=$-; _fi=$IFS; IFS=' '; set -f; _ff=''; for _fv in $1; do case $_fv in "$2="*) _ff=1; _fv=${_fv#"$2="}; break ;; esac; done
  IFS=$_fi; case $_fo in *f*) ;; *) set +f ;; esac; [ -z "$_ff" ] || printf '%s\n' "$_fv"; }
rowsof() { awk "$KV"' ($1 == "published" || $1 == "amended") && kv("step") == s { print kv("rows") }' s="$1" "${2:-$T/lg}" | tr ',' '\n' | grep -v '^-*$' | sort -u; }
# BL-B1 R1 (F-48), GitHub manual: newst <step>, the step's newest open step or skeleton ticket, the one a row no ticket held goes to;
# acc <row>, the handed record holds the row accepted (either accepted state)
newst() { [ -f "$T/ns.$1" ] || opn | awk -v s="$1" "$KV"' FILENAME == ARGV[1] { O[$1] = 1; next } ($1 == "published" || $1 == "amended") && ($2 in O) { L[$2] = $0 }
    END { for (n in L) { $0 = L[n]; if (kv("step") == s && kv("kind") ~ /^(step|skeleton)$/ && n + 0 > m + 0) m = n } print m }' - "$T/lg" > "$T/ns.$1"; cat "$T/ns.$1"; }
acc() { case $(state "$1") in accepted|accepted-by-ruling) true ;; *) false ;; esac; }
srows() { awk -F'\t' -v s="$1" '$1 == s { print $5 }' "$T/steps" | tr ' ' '\n' | grep -v '^$' || true; }
rline() { awk -F'|' "$TR"' { k = tr($1); id = (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) ? tr($2) : k } id == r { print; exit }' r="$1" "$T/inv"; }
rhash() { rline "$1" | git hash-object --stdin | cut -c1-12; }
# sentin <row> <step>: the row's hash as a ticket of that step last sent it (a row moved in from another step is unsent)
sentin() { awk "$KV"' ($1 == "published" || $1 == "amended") && kv("step") == s { K[$2] = 1 } $1 == "sent" && $2 == r && (kv("ticket") in K) { h = kv("hash") } END { print h }' r="$1" s="$2" "$(lgof "$2")"; }
# lgof <step>: the log a step is owed by: closed-outside tickets as never published. 0.26.10.29.2 (R4): for a step of a closed stage
# too, whose rows then go out again in a new ticket, the stage left closed (round.sh leaves its step closed)
lgof() { echo "$T/lgc"; }
lim() { awk -F'\t' -v r="$1" '$1 == r && $2 == "row" && $6 ~ /^(limit|later|record)$/ { f = 1 } END { exit !f }' "$T/rows" || case "$(state "$1")" in known-limit) true ;; *) [ -s "$T/wait" ] && grep -qxF "$1" "$T/wait" ;; esac; }
# waits <step>: its rows that wait for the owner's answer ($T/wait), with commas
waits() { srows "$1" | grep -xF -f "$T/wait" | paste -sd, - | sed 's/,/, /g'; }
# allwait <step>: every row of it is left out (lim), one at least for the owner's answer: no ticket of it is owed yet
allwait() { [ -s "$T/wait" ] && [ -n "$(waits "$1")" ] && [ -z "$(srows "$1" | while IFS= read -r r; do lim "$r" || echo "$r"; done)" ]; }
owed() { awk -F'\t' -v r="$1" '$1 == r && $2 == "row" && $7 ~ /(^| )(owed-[a-z]+|seam)( |$)/ { f = 1 } END { exit !f }' "$T/rows"; }

# q <file>: each line of the file quoted (`> `)
q() { sed 's/^/> /; s/^> $/>/' "$1"; }
# the step section (§1.1 §10, brief.sh steplines, archrows, callrows copied): the step's line and its builds-on lines
# from the kept plan, the shared: line, the module table's rows of its modules, then those it may call, at most 40
stepsec() {
  _pf=$PF; if manual && ! awk -F'\t' -v s="$1" '$1 == s { f = 1 } END { exit !f }' "$T/steps"; then   # GM-3 U4: a step left with only retired tests
    for _h in $(grep '^plan-change ' .vid/metrics-events 2>/dev/null | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p' | sed -n '1!G;h;$p'); do
      grep -qE "^[[:space:]]*step[[:space:]]+$1[[:space:]]*[|]" ".vid/plans/$_h.plan" 2>/dev/null && { _pf=.vid/plans/$_h.plan; break; }; done; fi
  awk -v st="$1" "$TR"' /^[ \t]*step[ \t]/ { n = split($0, f, "|"); id = tr(f[1]); sub(/^step[ \t]+/, "", id); id = tr(id); L[id] = $0
      for (k = 2; k <= n; k++) { x = tr(f[k]); if (x ~ /^builds-on:/) B[id] = tr(substr(x, 11)) } }
    END { if (!(st in L)) exit 1; print L[st]; n = split(B[st], a, /[ ,\t]+/); for (k = 1; k <= n; k++) if (a[k] != "" && a[k] != "-" && (a[k] in L)) print L[a[k]] }' "$_pf" > "$T/sl" || ref "$1 is no step of the recorded plan $PH"
  grep -m 1 '^[[:space:]]*shared:' "$PF" >> "$T/sl" || true
  _m=$(sed -n 1p "$T/sl" | awk -F'|' '{ for (k = 2; k <= NF; k++) { x = $k; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x ~ /^modules:/) print substr(x, 9) } }')
  awk -v mods="$_m" 'function nm(s) { gsub(/^[ \t`]+|[ \t`]+$/, "", s); gsub(/\./, "/", s); sub(/\/+$/, "", s); return s }
    BEGIN { n = split(mods, a, /[ ,\t]+/); for (k = 1; k <= n; k++) if (a[k] != "") M[nm(a[k])] = 1 }
    /^[ \t]*\|/ { if (!col) { n = split($0, c, "|"); for (k = 2; k < n; k++) { x = c[k]; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x == "Module") col = k; if (x == "Dependents") dc = k } if (col) { hdr = $0; got = 1 } next }
      if ($0 ~ /^[ \t]*\|[ \t:|-]*$/) { sep = $0; next } split($0, c, "|"); if (nm(c[col]) in M) { O[++r] = $0; next }
      if (dc) { m = split(c[dc], d, /[ ,]+/); for (k = 1; k <= m; k++) { x = nm(d[k]); if (x == "all" || (x in M)) { C[++s] = $0; break } } } next }
    col && !/^[ \t]*\|/ { col = 0; dc = 0 }
    END { if (!r && !s) exit; print ""; print hdr; if (sep != "") print sep; t = 0; for (k = 1; k <= r; k++) if (++t <= 40) print O[k]; for (k = 1; k <= s; k++) if (++t <= 40) print C[k]
      if (t > 40) printf "(+%d rows: ARCHITECTURE.md)\n", t - 40 }' "$T/arch" >> "$T/sl"; }
# reqs: from $T/ids — $T/rl (each row's inventory line), $T/dfids (a ROW's derived-from tokens, as brief.sh; another
# row's items), $T/items and $T/itemids (each effective line, whole, once, in brief.sh's order), $T/ans (the answers
# their source: fields cite, then those whose settles: or unchanged: names one of the items or rows, each answer once, its newest
# row), $T/rules (brief.sh's rulerows), $T/decs (brief.sh's builder join)
reqs() {
  : > "$T/itemids"   # R3: each ticket's own, so due's rewrites carry nothing from one open ticket into the next
  awk -F'|' -v IDS="$T/ids" "$TR"' BEGIN { while ((getline l < IDS) > 0) W[l] = ++n } { k = tr($1); id = (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) ? tr($2) : k; if ((id in W) && !(id in L)) L[id] = $0 }
    END { for (i = 1; i <= n; i++) for (id in W) if (W[id] == i && (id in L)) print L[id] }' "$T/inv" > "$T/rl"
  { awk -F'|' '{ id = $1; gsub(/^[ \t]+|[ \t]+$/, "", id); if (id ~ /^ROW-/) { n = split($7, a, /[ ,]+/); for (i = 1; i <= n; i++) if (a[i] != "") print a[i] } }' "$T/rl"
    awk -F'\t' -v IDS="$T/ids" 'BEGIN { while ((getline l < IDS) > 0) W[l] = 1 } ($1 in W) && $1 !~ /^ROW-/ && $2 == "row" { n = split($4, b, " "); for (i = 1; i <= n; i++) print b[i] }' "$T/rows"; } | sort -u > "$T/dfids"
  awk -F'|' -v DF="$T/dfids" -v IT="$T/itemids" '{ id = $1; gsub(/^[ \t]+|[ \t]+$/, "", id); if (!(id in L)) L[id] = $0 }
    END { while ((getline i < DF) > 0) if (i in L) { print L[i]; print i > IT } }' "$T/eff" > "$T/items"
  awk '/^```/ { if (b == "") { b = substr($0, 4); sub(/[ \t].*/, "", b); if (b == "") b = "-" } else b = ""; next }
    b == "vid-prd-answers" && !/^[ \t]*#/ { id = $0; sub(/[ \t]*\|.*/, "", id); sub(/[ \t]+AMENDED$/, "", id); if (id ~ /^A-[0-9]+$/) L[id] = $0 }
    END { for (k in L) print k "\t" L[k] }' "$T/prd" > "$T/ansall"
  awk -F'|' '{ for (i = 2; i <= NF; i++) { f = $i; gsub(/^[ \t]+|[ \t]+$/, "", f); if (index(f, "source:") == 1) while (match(f, /A-[0-9]+/)) { print substr(f, RSTART, RLENGTH); f = substr(f, RSTART + RLENGTH) } } }' "$T/items" | awk '!s[$0]++' > "$T/anc"
  # then each answer no source: cites whose settles: or unchanged: names one of the ticket's items or rows, in the answers' order
  awk -F'\t' -v IT="$T/itemids" -v IDS="$T/ids" -v C="$T/anc" 'BEGIN { while ((getline l < IT) > 0) N[l] = 1; while ((getline l < IDS) > 0) N[l] = 1; while ((getline l < C) > 0) CI[l] = 1 }
    !($1 in CI) { n = split(substr($0, length($1) + 2), f, "|"); for (i = 2; i <= n; i++) { x = f[i]; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x !~ /^(settles|unchanged):/) continue
        sub(/^[a-z]+:[ \t]*/, "", x); m = split(x, a, /[ ,]+/); for (k = 1; k <= m; k++) if (a[k] in N) { print $1; next } } }' "$T/ansall" | sort -t- -k2,2n >> "$T/anc"
  awk -F'\t' 'NR == FNR { L[$1] = substr($0, length($1) + 2); next } ($1 in L) { print L[$1] }' "$T/ansall" "$T/anc" > "$T/ans"
  awk -F'|' -v idf="$T/itemids" "$WHOLE"' BEGIN { while ((getline l < idf) > 0) if (l != "") I[++ni] = l }
    { k1 = $1; gsub(/^[ \t]+|[ \t]+$/, "", k1); if (k1 != "rule") next
      for (i = 2; i <= NF; i++) { f = $i; gsub(/^[ \t]+|[ \t]+$/, "", f); if (index(f, "origin:") != 1) continue; for (k = 1; k <= ni; k++) if (has(f, I[k])) { print; next } } }' "$T/inv" > "$T/rules"
  { cat "$T/ids" "$T/dfids"; awk -F'|' '{ x = $2; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x ~ /^RULE-[0-9]+$/) print x }' "$T/rules"; } > "$T/joinids"
  # FP-P3 R5: after the rules it quotes, each exception and suppression line whose fourth field names one of them or one of the
  # ticket's own rule rows, once, in the inventory's order (the decision join above reads the rules alone, as before)
  { awk -F'|' '{ x = $2; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x ~ /^RULE-[0-9]+$/) print x }' "$T/rules"; grep '^RULE-[0-9]*$' "$T/ids" || true; } > "$T/rids"
  awk -F'|' -v RF="$T/rids" "$TR"' BEGIN { while ((getline l < RF) > 0) R[l] = 1 } { k = tr($1) } (k == "exception" || k == "suppression") && (tr($4) in R)' "$T/inv" > "$T/rexc"; cat "$T/rexc" >> "$T/rules"
  SC='function sc(f,   n, a, k) { n = split(f, a, /[ ,]+/); for (k = 1; k <= n; k++) if (a[k] != "n/a" && index(a[k], "/") > 1) print substr(a[k], 1, index(a[k], "/") - 1) }'
  awk -F'|' "$TR$SC"' tr($1) ~ /^ROW-/ { sc(tr($5)) }' "$T/inv" | sort -u > "$T/scall"; awk -F'|' "$TR$SC"' tr($1) ~ /^ROW-/ { sc(tr($5)) }' "$T/rl" | sort -u > "$T/scbrief"
  awk -F'|' '{ for (i = 8; i <= NF; i++) { f = $i; gsub(/^[ \t]+|[ \t]+$/, "", f); if (f ~ /^divergence:/) { sub(/^divergence:[ \t]*/, "", f); n = split(f, a, /[ ,]+/); for (k = 1; k <= n; k++) if (a[k] ~ /^DIF-[0-9]+$/) print a[k] } } }' "$T/rl" | sort -u > "$T/difbrief"
  sed -n 1p "$T/sl" | awk -F'|' 'function nm(s) { gsub(/^[ \t`]+|[ \t`]+$/, "", s); gsub(/\./, "/", s); sub(/\/+$/, "", s); return s }
    { for (k = 2; k <= NF; k++) { x = $k; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x ~ /^modules:/) { n = split(substr(x, 9), a, /[ ,\t]+/); for (i = 1; i <= n; i++) if (a[i] != "") print nm(a[i]) } } }' > "$T/stepmods"
  # 0.26.10.29.5 (DP-1 R5): $T/named, the ids `writer.sh name` named for this ticket's step (.vid/tw/named), joined whatever their label, as brief.sh's --decisions
  awk -v s="$S" '$1 == s { n = split($2, a, ","); for (i = 1; i <= n; i++) if (a[i] != "") print a[i] }' .vid/tw/named > "$T/named" 2>/dev/null || : > "$T/named"
  # brief.sh's section 3 join, copied: the id join (every field, why: included), a label's items, the safe rule narrowed to the step's screens.
  # FP-P3 R1: where they now differ, the join decides which decisions a ticket carries, and a second test how: in full ($T/decs) a decision
  # naming one of the ticket's own rows (whole id) or whose applies-to: names one, one RM named for its step, a project-wide one (scope:
  # project, or unlabelled naming no id), and the chain their replaced-by: marks name; every other one the join takes one index line
  # ($T/decx, `- D-<n>: <its first words>`, in DECISIONS.md's order, its words rewritten as a quoted line is, A1, before the cut). brief.sh quotes every one in full, as before
  awk -v jf="$T/joinids" -v saf="$T/scall" -v sbf="$T/scbrief" -v dbf="$T/difbrief" -v smf="$T/stepmods" -v nmf="$T/named" -v idf="$T/ids" -v DX="$T/decx" "$WHOLE$CUT$A1"'
    function anyid(s,   o, q, x, y) { q = s; o = 0; while (match(q, /(ROW|REQ|RULE)-[0-9]+/)) { x = (o + RSTART > 1) ? substr(s, o + RSTART - 1, 1) : ""; y = substr(s, o + RSTART + RLENGTH, 1); if (x !~ /[A-Za-z0-9_-]/ && y !~ /[A-Za-z0-9_-]/) return 1; o += RSTART; q = substr(s, o + 1) } return 0 }
    function label(   n, k, f, t, m, a, i2) { split("", AP); nap = 0; n = split($0, t, "|")
      for (k = 2; k <= n; k++) { f = t[k]; gsub(/^[ \t]+|[ \t]+$/, "", f)
        if (f ~ /^scope:[ \t]*project$/) return "project"
        if (f ~ /^applies-to:/) { sub(/^applies-to:[ \t]*/, "", f); m = split(f, a, /[ ,]+/); for (i2 = 1; i2 <= m; i2++) if (a[i2] != "") AP[++nap] = a[i2]; return "applies" } }
      return "" }
    BEGIN { while ((getline l < jf) > 0) { J[++nj] = l; JS[l] = 1 } while ((getline l < saf) > 0) SA[++ns] = l; while ((getline l < sbf) > 0) SB[l] = 1
      while ((getline l < dbf) > 0) DB[l] = 1; while ((getline l < smf) > 0) SM[l] = 1; while ((getline l < nmf) > 0) N["**" l "**"] = 1
      while ((getline l < idf) > 0) if (l != "") { OW[++no] = l; OWS[l] = 1 } printf "" > DX }
    function mnm(s) { gsub(/\./, "/", s); sub(/\/+$/, "", s); return s }
    # 0.26.10.28.5 (R2): a decision about the settings of ViD itself never reaches a ticket, whatever its label or join: it carries the mark
    # `| about: vid-settings` beside its label, or it records keys of the records of ViD (.vid/budget and its keys), as a project made before the mark has it
    function own(   n, t, k, f) { n = split($0, t, "|"); for (k = 2; k <= n; k++) { f = t[k]; gsub(/^[ \t]+|[ \t]+$/, "", f); if (f ~ /^about:[ \t]*vid-settings$/) return 1 }
      return (index($0, ".vid/budget") || $0 ~ /(^|[^A-Za-z0-9_-])(stacks|memory-headroom-mb|claims-per-slice|wall-hours-per-slice|court-seconds|builder-context-tokens|chunk-seconds|unverified-rows|env-mb|silence-minutes|startup-minutes|run-limit-minutes|builders-target|builder-tool|codex-model|codex-effort)=/) }
    own() { next }
    # IR I3 (brief.sh'"'"'s emit, copied): line i, then each line its rule part'"'"'s `replaced-by:` mark names, whatever their
    # labels, each line once in the section; a line about ViD'"'"'s own settings is never one of them (own(), above)
    function emit(i,   p, r, n, t, k, f, m, a, q) { if (i in P) return; P[i] = 1; print L[i]
      p = index(L[i], " | why:"); r = p ? substr(L[i], 1, p - 1) : L[i]
      n = split(r, t, "|"); for (k = 2; k <= n; k++) { f = t[k]; gsub(/^[ \t]+|[ \t]+$/, "", f)
        if (f ~ /^replaced-by:/) { m = split(substr(f, 13), a, /[ ,]+/); for (q = 1; q <= m; q++) if (a[q] in ID) emit(ID[a[q]]) } } }
    { L[++nl] = $0; if (match($0, /^- \*\*D-[0-9]+\*\*/) && !(substr($0, 5, RLENGTH - 6) in ID)) ID[substr($0, 5, RLENGTH - 6)] = nl
      hit = 0; if (match($0, /\*\*D-[0-9]+\*\*/) && (substr($0, RSTART, RLENGTH) in N)) hit = 1   # a named id always stays, the settings own() apart
      for (i = 1; !hit && i <= nj; i++) if (has($0, J[i])) hit = 1
      lab = label()
      for (i = 1; !hit && i <= nap; i++) if ((AP[i] in JS) || (AP[i] in SB) || (AP[i] in DB)) hit = 1
      for (i = 1; !hit && i <= nap; i++) if (mnm(AP[i]) in SM) hit = 1
      if (!hit && (lab == "project" || (lab == "" && !anyid($0)))) { named = 0; mine = 0; for (i = 1; i <= ns; i++) if (has($0, SA[i])) { named = 1; if (SA[i] in SB) mine = 1 } hit = (!named || mine) }
      if (hit) H[nl] = 1
      # FP-P3 R1: the second test, in full or an index line
      full = (match($0, /\*\*D-[0-9]+\*\*/) && (substr($0, RSTART, RLENGTH) in N)) || lab == "project" || (lab == "" && !anyid($0))
      for (i = 1; !full && i <= no; i++) if (has($0, OW[i])) full = 1
      for (i = 1; !full && i <= nap; i++) if (AP[i] in OWS) full = 1
      if (full) FU[nl] = 1 }
    # FP-P3 R1: chain <i> <set>, line i and the lines its replaced-by: mark names, whatever their labels, into F (in full) or JN (the join)
    function chain(i, w,   p, r, n, t, k, f, m, a, q) { if (w == "F") { if (i in F) return; F[i] = 1 } else { if (i in JN) return; JN[i] = 1 }
      p = index(L[i], " | why:"); r = p ? substr(L[i], 1, p - 1) : L[i]
      n = split(r, t, "|"); for (k = 2; k <= n; k++) { f = t[k]; gsub(/^[ \t]+|[ \t]+$/, "", f)
        if (f ~ /^replaced-by:/) { m = split(substr(f, 13), a, /[ ,]+/); for (q = 1; q <= m; q++) if (a[q] in ID) chain(ID[a[q]], w) } } }
    END { for (i = 1; i <= nl; i++) if (i in H) { chain(i, "JN"); if (i in FU) chain(i, "F") }
      for (i = 1; i <= nl; i++) if ((i in H) && (i in F)) emit(i)
      for (i = 1; i <= nl; i++) if ((i in JN) && !(i in F) && match(L[i], /^- \*\*D-[0-9]+\*\*[ \t]*/)) { id = substr(L[i], 5, RLENGTH - 4); sub(/\*\*[ \t]*$/, "", id); print "- " id ": " cut(profx(unq(unptr(substr(L[i], RLENGTH + 1))))) > DX } }' "$T/dec" > "$T/decs"
}
# rowsec: each row's inventory line less the fields a ticket leaves out (a test path, proved-red:, golden:, a one-path census, a
# seam's evidence paths, module:, match:), quoted, then its marks, a fix's reason. A rule's or hostility row's test or
# census field that is one path is the path left out; a ROW's `owed:` test field is kept less each word holding a / that does
# not start /vid (a test path the field names; `owed: paid by /vid deploy gate N` stays whole)
rowsec() {
  awk -F'|' -v ST="$T/rows" "$TR$A1"' function clean(v,   n, a, i, o) { n = split(v, a, " "); o = ""; for (i = 1; i <= n; i++) o = o (o == "" ? "" : " ") (prof(a[i]) != "" ? "(a word)" : a[i]); return o }
    BEGIN { while ((getline l < ST) > 0) { split(l, a, "\t"); if (a[2] == "row") { M[a[1]] = a[7]; if (index(a[11], "actor: (process)") || a[7] ~ /journey/) P[a[1]] = 1 } } }
    { k = tr($1); id = (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) ? tr($2) : k; m = split($0, f, "|"); o = ""
      for (i = 1; i <= m; i++) { x = tr(f[i]); y = x; sub(/[ \t].*/, "", y)
        if (x ~ /^(proved-red|golden|module|match):/ || (x ~ /^evidence:/ && x !~ /^evidence:[ \t]*owed$/) || (k ~ /^ROW-/ && i == 8 && x !~ /^owed:/ && y ~ /\//) || x ~ /^owed:[ \t]*prerequisite/ || (k ~ /^(rule|hostility)$/ && i >= 4 && x !~ /[ \t:]/ && x ~ /\//)) continue
        if (k ~ /^ROW-/ && i == 8 && x ~ /^owed:/) { n8 = split(f[i], w8, " "); o8 = ""; for (j = 1; j <= n8; j++) if (!index(w8[j], "/") || index(w8[j], "/vid") == 1) o8 = o8 (o8 == "" ? "" : " ") w8[j]; f[i] = " " o8 " " }
        o = o (o == "" ? "" : "|") f[i] }
      sub(/[ \t]+$/, "", o); print "> " o; print "- " id " marks: " (M[id] == "" ? "none" : M[id]) (id in P ? "; run with the product'"'"'s processes" : "")
      if (W != "") { m = split(W, wp, "; "); v = W; for (j = 1; j <= m; j++) if (index(wp[j], id ": ") == 1) { v = substr(wp[j], length(id) + 3); break } print "- " id ((v ~ /^no test shows /) ? ": " clean(v) "; the row stays accepted, add the test that shows it" : (v ~ /^could not run there: /) ? " " clean(v) "; make its test run on the deployed test site" : " failed: " clean(v)) } }' W="${WHY:-}" "${1:-$T/rl}"; }   # PB-5: a row of a staging run that could not run there
# lists: $T/reg and $T/flt — the regression rows (accepted or by ruling, of the golden path, a journey, a protection row
# with fault-proven, a shell or reachability row, a rule row (v0.26.10.26.4 R5), a row of a bug finding, a reached row; never a known limit, a
# deploy-owed row or the ticket's own) and the faulted rows (the ticket's rows not deploy-owed: every protection row with
# its disable: note, a journey's lowest transition, every other row, a service row (FB-4 A2) apart); in GitHub auto a ticket so
# lists every row but its deploy-owed, seam and service rows, a row that could not run on the deployed test site and a journey's
# other transitions, and each needs its fault at the head, red or not; in GitHub manual, of the other rows, only one whose number
# is a multiple of ten is listed, and a row of a finding (`origin: finding`) always; a reached-rows ticket's rows are regression
# rows, faulted only when retested (T4)
# The regression rows are told apart (docs/specs/STEP-TESTS-SPEC.md §1, §2): one that runs at this ticket goes to $T/reg, every other to $T/lef, the
# ticket's `## Left to the closes`: a row the step's close and the stage's full run run (lib.sh tkrows). It runs at the ticket when a ruling or a changed
# requirement reached it (a reached ticket's own rows too), or as a quick check of a product-wide rule: marked rule, or protection with its
# fault proven, and not over the limit results.sh over knows; one whose time is not known runs. A row accepted once (.vid/decide/record) that is
# failing or held now goes to $T/lef whatever it is, so that no ticket written while it is red loses it for the closes.
# R9, as docs/specs/FLOW-WAITS-SPEC.md (A4) has it: once a step of its own rows is closed, no close is sure to run what it leaves: every row but a red one runs at it. A row of a later
# stage than the ticket's runs at it too: its own stage's full run asks no such row. A ticket whose file lacks the section went out with one list: it keeps one, whole
two() { [ "$NUM" = pending ] || [ ! -f "$OUT/issue-$NUM.md" ] || grep -qx '## Left to the closes' "$OUT/issue-$NUM.md" 2>/dev/null; }
# slows: $T/over, the accepted rule and protection rows whose tests took longer, once a process; none when they cannot be read, so each runs
slows() { [ ! -f "$T/over" ] || return 0; awk -F'\t' -v ST="$T/st" 'BEGIN { while ((getline l < ST) > 0) { split(l, a, "\t"); if (a[1] == "rs") S[a[2]] = a[3] } } $2 == "row" && S[$1] ~ /^accepted(-by-ruling)?$/ && $7 ~ /(^| )(rule|protection)( |$)/ { print $1 }' "$T/rows" > "$T/ov0"
  sh "$HERE/results.sh" over < "$T/ov0" > "$T/over" 2>/dev/null || : > "$T/over"; }
# leftsec: the section as the ticket holds it, one sentence for every kind
leftsec() { printf '\n## Left to the closes\n\n'; if [ -s "$T/lef" ]; then printf 'Not run on this ticket, and not passed here. The next close that covers this ticket, its step'"'"'s or its stage'"'"'s, runs each of them, and does not end while one is red.\n\n'; cat "$T/lef"; else echo none; fi; }
lists() {
  : > "$T/lef"; _tw=''; _all=''; ! two || { _tw=1; ! awk -F'\t' -v TD="$T" 'BEGIN { while ((getline l < (TD "/ids")) > 0) W[l] = 1; while ((getline l < (TD "/st")) > 0) { split(l, a, "\t"); if (a[1] == "closed") C[a[2]] = 1 }
      while ((getline l < (TD "/steps")) > 0) { split(l, a, "\t"); if (a[1] in C) for (n = split(a[5], b, " "); n; n--) if (b[n] in W) x = 1 } exit !x }' || _all=1; [ -n "$_all" ] || slows; }
  G=$(awk -F'\t' '$6 == "skeleton" { print $5; exit }' "$T/steps")   # GM M8: GitHub manual decides on the team's own results; MN keeps its faulted rows as before
  awk -F'\t' -v IDS="$T/ids" -v ST="$T/st" -v G=" $G " -v RC=" $REACH " -v RG="$T/reg" -v FL="$T/flt" -v K="$K" -v CW="${WHY:-}" -v MN="$(! manual || echo 1)" -v LF="${_tw:+$T/lef}" -v OV="$T/over" -v AL="$_all" -v GS="${STG:-}" '
    function now(r, m) { return AL != "" || (GS ~ /^[0-9]+$/ && sg[r] ~ /^[0-9]+$/ && sg[r] + 0 > GS + 0) || has(RC, r) || (K == "reached" && (r in W)) || ((has(m, "rule") || (has(m, "protection") && F[r] == "fp")) && !(r in SL)) }
    BEGIN { while (LF != "" && (getline l < OV) > 0) { split(l, a, "\t"); SL[a[1]] = 1 } while (LF != "" && (getline l < ".vid/decide/record") > 0) REC[l] = 1
      while ((getline l < IDS) > 0) W[l] = 1; while ((getline l < ST) > 0) { split(l, a, "\t"); if (a[1] == "rs") { S[a[2]] = a[3]; F[a[2]] = a[4] } } }
    function has(m, x) { return index(" " m " ", " " x " ") }
    $2 == "tr" { k = $1; sub(/.*-T/, "", k); if (!($3 in lo) || k + 0 < lo[$3]) { lo[$3] = k + 0; ft[$3] = $1 } next }
    $2 == "row" { o[++n] = $1; mk[$1] = $7; cl[$1] = $6; sg[$1] = $5; d = $11; dis[$1] = ""; p = index(d, "disable: "); if (p) { x = substr(d, p); q = index(x, " · "); dis[$1] = q ? substr(x, 1, q - 1) : x } bug[$1] = (d ~ /(^| · )origin: finding([ -]|$)/) }
    END { for (i = 1; i <= n; i++) { r = o[i]; m = mk[r]; ow = (m ~ /(^| )(owed-[a-z]+|seam)( |$)/)
        if ((r in W) && K != "reached") { if (ow || index("; " CW, "; " r ": could not run there: ")) continue; k = r; sub(/^[A-Z]+-/, "", k)
          if (has(m, "protection")) { print "- " r ": make this row'"'"'s fail-if true, and nothing else; its disable: note, quoted:" > FL; d = dis[r]; sub(/[ \t]+$/, "", d); print "> " (d == "" ? "disable: none" : d) > FL }
          else if (has(m, "journey")) print "- " (ft[r] == "" ? r : ft[r]) " (of the journey " r "): make this transition'"'"'s fail-if true, and nothing else" > FL
          else if ((MN == "" || k % 10 == 0 || bug[r]) && !has(m, "service")) print "- " r ": make this row'"'"'s fail-if true, and nothing else" > FL; continue }
        rd = ((S[r] == "failing" || S[r] == "held") && (r in REC) && !(r in W))
        if ((S[r] == "accepted" || S[r] == "accepted-by-ruling" || rd) && !ow && cl[r] != "limit" && (has(G, r) || has(m, "journey") || (has(m, "protection") && F[r] == "fp") || has(m, "shell") || has(m, "reachability") || has(m, "rule") || bug[r] || has(RC, r))) { if (!rd && (LF == "" || now(r, m))) print "- " r > RG; else print "- " r > LF } } }' "$T/rows"   # v0.26.10.26.4 (R5): an accepted rule row, kept armed
  touch "$T/reg" "$T/flt"; }
# lod: $T/lod, the spec's list as it stands at $AT, for inventory.sh's readings of it (IVN); 1 without PRD.md's `detail:`
lod() { awk '/^## /{exit} /^detail:/{f = 1} END{exit !f}' "$T/prd" || return 1; IVN=$(cd "$(dirname "$0")" && pwd)/inventory.sh; [ ! -d "$T/lod" ] || return 0
  mkdir "$T/lod"; for _f in PRD.md INVENTORY.md NOTES.md PLAN.md; do git show "$AT:$_f" > "$T/lod/$_f" 2> /dev/null || rm -f "$T/lod/$_f"; done; }
# fcases (SPEC-DETAIL-SPEC.md, R8): a faulted row that was several tests before the merge owes a break for each of them that is serious or protects a must-never-break
# item (inventory.sh notes --faults), named on its line, `a break for each of its cases [1] [3], one at a time: …`, as checks/results.sh reads it. In GitHub manual the
# choice of an ordinary row by its number is made on those tests' own numbers: a row none of whose tests is a multiple of ten leaves the list, one with such a test enters it
# A case another step or a deploy shows, or the owner gave up ($T/fex, top's), owes none here, and where no ticket will show it ($T/fgo) another of its test does; the ticket that shows one of an earlier row ($T/fsh) asks its break
# A reached ticket faults no row by its list, but a row it retests needs its breaks again: its lines that name cases go under Rows a ruling reached ($T/fcr)
fcases() { : > "$T/fcr"; lod || return 0; _fl=$T/flt; [ "$K" != reached ] || { _fl=$T/fl0; : > "$_fl"; }; ( cd "$T/lod" && sh "$IVN" notes --faults $({ cat "$T/ids"; cut -f1 "$T/fsh"; } | sort -u) $(sort -u "$T/fgo") ) > "$T/fcs" 2> /dev/null || :; [ -s "$T/fcs" ] || return 0   # GM M8: MN, in GitHub manual the breaks asked are the protection rows, a journey's lowest transition and a sample, the choice by number
  awk -F'\t' -v IDS="$T/ids" -v EXF="$T/fex" -v SHF="$T/fsh" -v FC="$T/fcs" -v RW="$T/rows" -v MN="$(! manual || echo 1)" -v CW="${WHY:-}" '
    function has(m, x) { return index(" " m " ", " " x " ") }
    BEGIN { while ((getline l < IDS) > 0) W[l] = 1; while ((getline l < EXF) > 0) EX[l] = 1; while ((getline l < SHF) > 0) SH[l] = 1
      while ((getline l < RW) > 0) { split(l, a, "\t"); if (a[2] != "row") continue; mk[a[1]] = a[7]; bug[a[1]] = (a[11] ~ /(^| · )origin: finding([ -]|$)/) }
      while ((getline l < FC) > 0) { split(l, p, " [|] "); split(p[1], a, " "); r = a[1]; k = p[2]; sub(/^N-/, "", k); if (!(r in mk) || mk[r] ~ /(^| )(owed-[a-z]+|seam)( |$)/ || index("; " CW, "; " r ": could not run there: ")) continue
        if (!(r in W) && !((r "\t" a[2]) in SH)) continue; if (!(r in ON)) { ON[r] = ""; O[++n] = r; by[r] = MN != "" && !has(mk[r], "protection") && !bug[r] }
        if (by[r] && ((k % 10) || ((r "\t" a[2]) in EX))) continue; IN[r] = 1; if ((r "\t" a[2]) in EX) continue; if (p[3] !~ /^other/ && !index(ON[r] " ", " " a[2] " ")) ON[r] = ON[r] " " a[2] } }
    { r = $0; sub(/^- /, "", r); sub(/:.*/, "", r); if (/^- / && (r in ON)) { if (!IN[r]) next; done[r] = 1; if (ON[r] != "") { x = $0; sub(/^- [^:]*: make this row.s fail-if true/, "", x); $0 = "- " r ": a break for each of its cases" ON[r] ", one at a time: make that case\047s result false" x } } print }
    END { for (i = 1; i <= n; i++) { r = O[i]; if (IN[r] && !(r in done) && !has(mk[r], "service") && (ON[r] != "" || (r in W))) print "- " r ": " (ON[r] != "" ? "a break for each of its cases" ON[r] ", one at a time: make that case\047s result false" : "make this row\047s fail-if true") ", and nothing else" } }' "$_fl" > "$T/flt2" || exit 1
  if [ "$K" = reached ]; then grep ': a break for each of its cases \[' "$T/flt2" > "$T/fcr" || :; else mv "$T/flt2" "$T/flt"; fi; }
# fcsay <file>: what a line that names cases asks, said once
fcsay() { _fc=$(sed -n 's/^- \([A-Z]*-[0-9]*\): a break for each of its cases \[\([0-9]*\)\].*/\1-case-\2/p' "$1" | head -n 1)
  [ -z "$_fc" ] || printf '\nA line that names cases asks a break of each, by itself, all in one report, the results under each in a folder of its own, named by the row and the case, as %s. It counts when a test of that very case fails under it. While one is missing, or could not be planted, the row is not proven.\n' "$_fc"; }
q_() { if [ -s "$1" ]; then q "$1"; else echo none; fi; }
# FP-P3 R1: decsec, the Decisions section: the decisions in full, then, when there are any, one unquoted lead line and the index lines
decsec() { [ -s "$T/decs" ] || [ -s "$T/decx" ] || { echo none; return 0; }; [ ! -s "$T/decs" ] || q "$T/decs"; [ -s "$T/decx" ] || return 0
  [ ! -s "$T/decs" ] || echo; printf 'Decisions on the items and modules this step touches, one line each by its first words; each is in full in the spec repository at the export above.\n\n'; q "$T/decx"; }
# laws: the sections of CLAUDE.md that bind the product, Import law and Design law, quoted; 0.26.10.28.1 (stage 9 R6, LW-03):
# the complexity law is this plugin's own law for ViD's checks, never quoted into a ticket
laws() { git cat-file -e "$AT:CLAUDE.md" 2>/dev/null || { echo 'none: the project has no CLAUDE.md'; return 0; }
  git show "$AT:CLAUDE.md" | awk '/^## / { on = ($0 ~ /^## (Import law|Design law)/); sk = 0 } on && /^```vid-placement/ { sk = 1; next } sk && /^```/ { sk = 0; next } on && !sk' > "$T/law"
  if [ -s "$T/law" ]; then q "$T/law"; else echo 'none: no section of CLAUDE.md binds the product'; fi; }
# stack: the stack and the hosting quoted; then, in both modes, only when ARCHITECTURE.md holds ## What the tests need, a lead line and that section's lines quoted (with none, nothing more: the ticket and its qhash as before)
stack() { printf 'The stack, decided at init:\n\n'; { git show "$AT:BASELINE.md" 2>/dev/null || true; } | awk '/^## Stack[ \t]*$/ { on = 1; next } on && /^## / { exit } on' > "$T/sk"; q_ "$T/sk"
  printf '\nThe hosting, decided at init:\n\n'; sed -n '/^```vid-hosting[[:space:]]*$/,/^```[[:space:]]*$/p' "$T/arch" | grep -v '^```' > "$T/ho" || true; q_ "$T/ho"
  awk '/^## What the tests need[[:blank:]]*$/ { on = f = 1; next } on && /^## / { exit } on { print } END { exit !f }' "$T/arch" > "$T/tn" || return 0
  printf '\nWhat the tests need from the design, decided at init. This ticket builds every test-only door it names, each off on production:\n\n'; q_ "$T/tn"; }
# GM-4 F16: no engines line recorded is the writer's refusal, wherever a ticket is written (write, and due's writings at a commit)
noeng() { ref "no engines line in .vid/tw/handed: the skeleton's head report declares them first, or the owner names them with the engines move (vid-accept-step's, through results.sh declare)"; }
# PB-5: cu, `yes` for a fix ticket of rows that could not run there (a fix line holds such rows alone)
cu() { case "; ${WHY:-}" in *': could not run there: '*) echo yes ;; esac; }
engines() { set -- $(sv eng); [ $# -gt 0 ] || noeng; printf '\n## Engines\n\n- primary: %s\n' "$1"; shift
  if [ -n "$(cu)" ]; then for e; do printf -- '- also: %s\n' "$e"; done; printf '\nEvery engine is asked: a row could not run on the deployed test site.\n'   # PB-5
  elif grep -q '^split' "$T/st"; then for e; do printf -- '- also: %s\n' "$e"; done; printf '\nEvery engine is asked: a row has failed in one engine and passed in another.\n'
  else printf '\nThe primary alone is asked: no row has yet failed in one engine and passed in another.\n'; fi; }
reached() { if [ -n "$REACH" ]; then for r in $REACH; do i=$(awk -F'\t' -v r="$r" '$1 == "reached" && $2 == r { v = $3 } END { print v }' "$T/st")
      case $i in REQ-*|INV-*) w="its requirement $i" ;; *) w="the line $i it rests on" ;; esac
      printf -- '- %s, %s changed%s:\n' "$r" "$w" "$(! owed "$r" || echo '; deploy-owed, so no regression row: kept, its state stands; rewritten, it is retested and owed again')"
      case $i in REQ-*|INV-*) awk -F'|' -v r="$i" '{ id = $1; gsub(/^[ \t]+|[ \t]+$/, "", id) } id == r { print "> " $0; exit }' "$T/eff" ;; *) rline "$i" | sed 's/^/> /' ;; esac; grep "^- $r: a break for each" "$T/fcr" || :; done; fcsay "$T/fcr"
  else echo none; fi; }
hist() { for r in $(cat "$T/ids"); do
    t=$(awk "$KV"' $1 == "published" && $2 != n && index("," kv("rows") ",", "," r ",") { printf "%s#%s", (c++ ? ", " : ""), $2 }' r="$r" n="$NUM" "$T/lg")
    x=$(awk -F'\t' -v r="$r" '$1 == "fix" && index("," $3 ",", "," r ",") && $5 != "" { printf "%s%s", (c++ ? "; " : ""), $5 }' "$T/st")
    [ -z "$t$x" ] || printf -- '- %s: its earlier tickets %s; its failing decisions, fix tickets and runs: %s.\n' "$r" "${t:-none}" "${x:-none}"; done > "$T/hi"
  if [ -s "$T/hi" ]; then cat "$T/hi"; else echo 'none: no row of this ticket has an earlier attempt'; fi; }
# reading (§1.1 §8): the spec repository by name, then each file of the export the ticket rests on, by its path there
xpaths() { git --git-dir=.vid/spec.git ls-tree -r -z --name-only "$1" > "$T/xz" 2>/dev/null && tr '\0' '\n' < "$T/xz"; }
# GM-4 K13: the place it quotes. With layout: one in GitHub manual, the folder spec-path: of the code repository (default docs/specs),
# where github.sh spec-publish mirrors the export, and, while the round's read shows the newest folder pull request (the log's
# spec-published line) open, that pull request, the team asked to merge it first; else, and in GitHub auto, where DevAgent reads the
# spec repository (K13), the spec repository
reading() { xpaths "$EXP" > "$T/xr" || ref "the export $EXP is not in .vid/spec.git: sh checks/github.sh spec-export"
  if [ "$(twkey layout)" = one ] && manual; then _sf=$(twkey spec-path); _sf=${_sf:-docs/specs}; _sf=${_sf%/}   # GM-4 K13
    _sp=$(fld "$(grep '^spec-published ' "$T/lg" | tail -n 1)" pr)
    if [ -n "$_sp" ] && awk -F'\t' -v p="$_sp" '$1 == "open" && $2 == p { f = 1 } END { exit !f }' .vid/round/read 2>/dev/null; then
      printf 'First merge pull request #%s, https://github.com/%s/pull/%s: it brings the spec ViD exported into the folder below. Work on this ticket once it is merged.\n\n' "$_sp" "$(twkey repo)" "$_sp"; fi
    printf 'The spec, in the folder https://github.com/%s/tree/main/%s of the code repository, at the export %s; each of its files, by its path there:\n\n' "$(twkey repo)" "$_sf" "$EXP"
  else printf 'The spec repository, https://github.com/%s, at the export %s; each of its files, by its path there:\n\n' "$(twkey spec-repo)" "$EXP"; fi; q "$T/xr"; }
# known (v0.26.10.25.3, R4): the findings the owner ruled known, each quoted, so a later grader reads them as the ticket's own words.
# FP-P3 R2: each line by the whole-id and path tests: in full when it names one of the ticket's rows, or names no id (an upper-case
# word, a dash and digits) and no path (a word with a / in it); one index line (CUT) when it names a path inside one of the step's
# modules (a path holding a module's name as whole segments, $T/stepmods as stepsec reads the step line); else left out, counted in
# one closing line
known() { [ -s .vid/tw/known-findings ] || { echo none; return 0; }
  awk -v IDS="$T/ids" -v SMF="$T/stepmods" -v KX="$T/kx" -v KC="$T/kc" "$WHOLE$CUT"' BEGIN { while ((getline l < IDS) > 0) if (l != "") R[++nr] = l; while ((getline l < SMF) > 0) if (l != "") M[++nm] = l; printf "" > KX }
    function inmod(w,   k) { gsub(/^[^A-Za-z0-9_.\/-]+|[^A-Za-z0-9_\/-]+$/, "", w); sub(/^\.\//, "", w); w = "/" w "/"; for (k = 1; k <= nm; k++) if (index(w, "/" M[k] "/")) return 1; return 0 }
    /^[ \t]*$/ { next }
    { for (k = 1; k <= nr; k++) if (has($0, R[k])) { print; next }
      id = ($0 ~ /(^|[^A-Za-z0-9_-])[A-Z]+-[0-9]+([^A-Za-z0-9_-]|$)/); pa = 0; im = 0; n = split($0, w, /[ \t]+/)
      for (k = 1; k <= n; k++) if (index(w[k], "/")) { pa = 1; if (inmod(w[k])) im = 1 }
      if (!id && !pa) { print; next } if (im) { print cut($0) > KX; next } c++ }
    END { print c + 0 > KC }' .vid/tw/known-findings > "$T/kf"
  [ ! -s "$T/kf" ] || q "$T/kf"; [ ! -s "$T/kx" ] || { [ ! -s "$T/kf" ] || echo; q "$T/kx"; }; _k=$(cat "$T/kc")
  if [ "$_k" != 0 ]; then { [ ! -s "$T/kf" ] && [ ! -s "$T/kx" ]; } || echo; echo "$_k more findings the owner ruled known are on other modules; none names these rows."
  elif [ ! -s "$T/kf" ] && [ ! -s "$T/kx" ]; then echo none; fi; }
lessons() { awk -F'\t' -v IDS="$T/ids" 'BEGIN { while ((getline l < IDS) > 0) W[l] = 1 } $1 == "lesson" { n = split($2, a, ","); for (i = 1; i <= n; i++) if (a[i] in W) { print "- " $3 " (" $2 ")"; c++; break } } END { if (!c) print "none" }' "$T/st"; }
# 0.26.10.29.5 (DP-1 R3): rule 2 keeps each decision's why: from every GR, not a fix ticket's alone; a fix ticket's failed: lines and History as before
# FB-3 A1.7, GM M8: in GitHub manual the team's own work alone: no grader and no second reviewer, whose work there is ViD's own review
roles() { if manual; then cat <<'R'
The team's work, by the names the asks use. They are labels: share the work out as you like, and say on each report, in its first line, who made it.

- DM, manager: claims the ticket and integrates the work.
- TA, test author: writes each row's tests from the row and its fail-if.
- TM, test manager: keeps the test environments and runs the tests.
- AN, test analyst: finds why a run failed when the cause is not plain.
- BU, builder: writes the product code until the row tests and the regression rows pass.
- FX, fixer: fixes failing rows, and builds fix tickets.
- MR, merger: does the team's own review of the code, merges, and then asks for ViD's decision.
- DP, deployer: deploys on ViD's okay, and reports each deploy.

The independence rules, which ViD takes the team's word it keeps:

1. TA and TM are never BU or FX. TA and TM may be one.
2. BU and FX never write, change or weaken a test.
3. TA never weakens a test below its row's promise. It may correct a test that asks more than the promise.
4. Where there is a spec repository, the team reads its main alone: its other branches are no part of the spec.
R
  return 0; fi; cat <<'R'
DevAgent's roles; each report names the role that made it:

- DM, DevAgent's manager: claims the ticket, starts DevAgent's agents and keeps them apart, and integrates their work.
- TA, test author: writes each row's tests from the row and its fail-if, before any product code, and commits them alone.
- TM, test manager: keeps the test environments, runs every test run reported to ViD, and plants each fault.
- AN, test analyst: finds why a run failed when the cause is not plain.
- BU, builder: writes the product code until the row tests and the regression rows pass.
- FX, fixer: fixes the failing rows of an open pull request, and builds fix tickets.
- GR, grader: gives each row its verdict, and writes each needed fault's change.
- SR, second reviewer: sorts GR's breached and unclear lines, once a ticket.
- MR, merger: does DevAgent's own review of the code, asks for ViD's decision, and merges once ViD accepts.
- DP, deployer: deploys on ViD's okay, and reports each deploy.

The independence rules, which ViD takes DevAgent's word it keeps:

1. TA, TM and GR are never BU or FX. TA and TM may be one agent.
2. GR is a separate agent, never TA or TM, in a fresh context: it reads the code, the tests and the results, never the reasoning of BU, FX, TA or TM. A GR writing a break at a later head is not told an earlier decision or a fix. GR reads the ticket without the why: of each decision, and a fix ticket also without its failed: lines and its History: the rows, the code and the results alone.
3. BU and FX never write, change or weaken a test.
4. Only TM's test runs are reported. DP reports deploys, and the deploy steps that are no row.
5. TA never weakens a test below its row's promise. It may correct a test that asks more than the promise; the row is then retested.
6. DM, AN, MR and DP may be any of DevAgent's agents, but each report names its role.
7. SR is a fresh agent, never the GR, BU, FX or TA of the ticket. It is given no earlier sorting, no fix history, no spend or time, no count either way, and no push to find problems, clear them, finish a ticket or keep it open.
8. DevAgent reads the spec repository's main alone: its other branches are no part of the spec.
R
}
# setup_ (FB-4 A5): the line of a step's own ticket (kind step or skeleton) whose step is the first to set up a module's data, by
# the planner's list (planner.sh setsup), read once a call, in $T/su, at the commit every quote is read at
setup_() { case $K in step|skeleton) ;; *) return 0 ;; esac
  if [ ! -f "$T/su" ]; then if [ -n "${VID_WRITER_AT:-}" ]; then set -- --at "$AT"; else set --; fi
    sh "$HERE/planner.sh" setsup --block "$PF" "$@" > "$T/su.x" 2>/dev/null || die 'planner.sh setsup failed'; mv "$T/su.x" "$T/su"; fi
  ! awk -F'\t' -v s="$S" '$1 == s { f = 1 } END { exit !f }' "$T/su" || echo '- Set up the data its modules own, as their rows above say, where no earlier ticket has.'; }
rowasks() { setup_; awk -F'\t' -v IDS="$T/ids" -v FU="$FU" -v MAN="${1:-}" 'BEGIN { while ((getline l < IDS) > 0) W[l] = 1 } ($1 in W) && $2 == "row" { m = " " $7 " "
      if (index(m, " protection ")) print "- " $1 ": its test'"'"'s failure message carries the line vid-forbidden-effect: " $1 ". A protection row names something that must never happen, and the line marks evidence of that thing alone."
      if (index(m, " seam ")) print "- " $1 ": the seam'"'"'s probe: its test makes one real action through the service, on staging."
      pm = " · " $11; pq = index(pm, " · peer: "); if (index(m, " seam ") && pq) { pm = substr(pm, pq + length(" · peer: ")); sub(/[^A-Za-z0-9._-].*$/, "", pm); if (pm != "" && pm != "outside") print "- " $1 ": reaches the member system " pm " through the contract its pin names, copied in ARCHITECTURE.md (where this system sends " pm " its own messages, the version it provides). Before staging, every test that reaches it uses a stand-in built from that block alone, never from answers saved on staging: an example'"'"'s input, its free: parts any value, gets its answer as written, a message example is sent at its trigger or when the test fires it by its id, any other input is refused, and each free part of an answer or a message takes a value other than the example'"'"'s, a value the examples repeat staying the same; where this system sends " pm " its own messages, the stand-in only receives them and refuses nothing. On staging its one real action goes to a deployed copy of " pm " that serves or reads that version, its answer as that example writes it, free parts aside; ask its address and access as a Question:, as any staging question is asked." }
      if (index(m, " service ")) print "- " $1 ": an outside service the developers can reach: its test makes one real action through the service, with the credentials the developers have; without them its case errors with a message that begins setup:, and that is no proof."
      if (index(m, " rule ")) print "- " $1 (MAN != "" ? ": when the report gives the number of places its test covered, zero places means the row fails." : ": the report gives the number of places its test covered; zero places means the row fails.")
      if ($1 ~ /^DIF-/) print "- " $1 ": a test difference: the test environment uses its test value as the stand-in, and the report names it."
      if (index($11, "actor: (process)") || index(m, " journey ")) print "- " $1 ": run with the product'"'"'s own declared processes, not inline."
      if (m ~ / (owed-[a-z]+|seam) /) D = D " " $1 } END { if (D != "") print "- Deploy-owed rows take part in " (FU == "" && MAN == "" ? "T1 and T5" : "T1") " only:" D "." }' "$T/rows"; }
qdasks() { printf '\nQuestions: a product question goes as a comment on this issue, its pull request or a run ask, its first line beginning Question: and naming the rows or step it concerns. Label the issue %sblocked only when the work cannot go on without the answer; otherwise build on your default, and say the default in the question. The merge waits until each question is answered or taken back.\n\nDecisions: the pull request'"'"'s body holds a section that begins with the line Decisions:, then one line a technical decision of the branch, "- what was chosen | why: the reason", or the one line Decisions: none. Each line names the text it rests on, or says new choice. A decision is a choice that picked between plausible alternatives, constrains later code, or would surprise a competent newcomer. A hand-rolled security mechanism (cryptography, one-time codes, session tokens, signing) is always one, and names the standard it implements; so is a change to stored data, naming what it changes and how it is rolled back. A new or extended lifecycle, the states a stored record moves through, is a question on this ticket before it is built. The scope of a decision is this ticket (only its own rows), this lane (modules only this lane builds), another lane (a module another lane builds or depends on) or the project (the stack, storage, sign-in, the error model); a line of the last two ends with | scope: project. A decision that touches the architecture, one that changes anything ARCHITECTURE.md states (a module added, removed, split or merged, what depends on what, a seam or an outside interface, the stack, the hosting, how the product stores its data) or whose scope is another lane or the project, is never settled here alone: before it is built, ask it as a comment on this issue whose first line begins Question: architecture —, with the default you build on; the work goes on with that default. Keep the section current from the first head on; ViD records it when the pull request merges. A pull request whose body lacks the section is not accepted: its decision reads not yet until the section is there.' "$PFX"; }   # the two paragraphs every ticket asks, in both modes; DR-7, DR-8.1 (ENGINEERS-WATCH): the scopes and the architecture question
# rowasks [manual]: the lines of the rows that ask more. masks (FB-3 A1.7): the asks in GitHub manual: the tests pass in the team's own results at the commit of main it asks about; a red run and a
# break are read if it makes one; no grade. No ask of a file for each engine
masks() {
  t1='- T1 (TA): write at least one test per row, per transition for a journey, its name matching the row'"'"'s id.'
  t3='- T3 (TM): the tests pass in your own results at the commit of main you ask about: every row and every regression row, in results files of any name, made by anyone.'
  t2='- T2 (TA, then TM; if you make one, it is read): the tests run before the product code, and seen to fail.'
  t4='- T4 (TM; if you make one, it is read): a deliberate break of a row, making its fail-if true and nothing else, with its test seen to fail under it. A test that still passes under its break is too weak, and its row fails.'
  case $K in
    reached) echo '- T1 (TA): for each row, keep its test when the changed clause is not one it tests, or rewrite it; when unsure, rewrite it. A rewritten test makes its row retested.'; echo "$t3"; echo "$t4" ;;
    skeleton) echo "$t1"; echo "$t3 The report declares the engines you run, the primary first, and how many test environments you run, when you can."; echo "$t4" ;;
    *) echo "$t1"
      if [ "$AO" = yes ]; then echo '- T3 (TM): the regression rows pass in your own results at the commit of main you ask about.'; printf '\nEvery row of this ticket is deploy-owed: its next staging, rehearsal or production run proves it.\n'
      else echo "$t2"; echo "$t3"; echo "$t4"; [ "$K" != fix ] || printf '\nIn this fix ticket TA first makes the test catch the reason.\n'; fi ;;
  esac; echo
  if [ -n "$FU" ]; then printf 'This ticket follows #%s, whose review was the step'"'"'s: ViD makes no review of this one. The stage'"'"'s grade, ViD'"'"'s too, reads its changes.\n\n' "$FU"
  elif [ "$K" != reached ]; then printf 'No grade is asked of you: once every row passes, ViD makes its own review of the ticket, once, from what its merged pull requests changed. Each test it then asks for is a request line of its decision.\n\n'; fi
  rowasks manual; qdasks
  printf '\n\nA decision line beginning analyst due asks you to find why the cases that could not run could not.\n\nResults: every report in ViD'"'"'s results format, by name: ViD contract '"$CONTRACT"'. What a report holds and when it counts is on the page on reports the product owner hands you.\n\nWork on any branch, from the base above, in as many pull requests into main as you need; the body of each begins ticket: #, then this issue'"'"'s number, or a sub-issue'"'"'s. Merge them, push the results at a commit of main, then ask here: a comment on this issue whose first line is vid: decide, then that commit'"'"'s full id.\n'; }
asks() {
  if manual; then masks; return 0; fi   # FB-3 A1.7, GM M8
  t3='- T3 (TM): at the pull request'"'"'s head, run every row and every regression row, in each asked engine.'
  t4='- T4 (GR, then TM): at the same head, GR writes each needed fault'"'"'s change: make this row'"'"'s fail-if true, and nothing else; a later head may plant a row'"'"'s earlier patch again. TM plants it and runs the faulted row'"'"'s test and the control'"'"'s, in the primary engine; TM picks each control, a row or another case of the faulted row that passed at this head'"'"'s T3. The needed faults: the faulted rows'"'"', each row with no red'"'"'s, each retested row'"'"'s.'
  t5='- T5 (GR, SR): at the ticket'"'"'s first head alone, two fresh GRs, each in its own blind copy, grade each row against its fail-if, the grading checklist and the test differences, a screen row also against the design, and their lines are combined. SR sorts what the grade leaves, once. No later head has a grade or a sort.'
  case $K in
    reached) echo '- T1 (TA): for each row, keep its test when the changed clause is not one it tests, or rewrite it; when unsure, rewrite it. A rewritten test makes its row retested. When every test is kept, commit nothing but one empty commit naming the kept rows, so the pull request has a head.'; echo "$t3"; echo "$t4" ;;   # v0.26.10.26.7 (R6, W-8)
    *) echo '- T1 (TA): write at least one test per row, per transition for a journey, its name matching the row'"'"'s id.'
      if [ "$K" = skeleton ]; then echo '- T3 (TM): at the pull request'"'"'s head, run every row in each engine you declare. The head report declares the engines, the primary first, and how many test environments you run.'
        echo '- T4 (GR, then TM): at the same head, the skeleton'"'"'s fault: GR writes the change that makes its rows'"'"' fail-if true, and nothing else; TM plants it and runs the rows'"'"' tests in the primary engine, with no control.'; echo "$t5"
        printf '\nThere is no T2: the skeleton has no red, so its fault stands in for it.\n'
      elif [ "$AO" = yes ]; then echo '- T3 (TM): at the pull request'"'"'s head, run the regression rows, in each asked engine.'; [ -n "$FU" ] || echo "$t5"
        printf '\nEvery row of this ticket is deploy-owed: no red and no fault, so no T2 and no T4; its next staging, rehearsal or production run proves it.\n'
      elif [ -n "$(cu)" ]; then echo "$t3"; [ -n "$FU" ] || echo "$t5"; printf '\nIts rows could not run on the deployed test site: their tests are made to run there, with no red and no fault, so no T2 and no T4; T3 at the head proves them.\n'   # PB-5
      else printf '%s%s\n' '- T2 (TA, then TM): TA commits those tests alone, before any product code; TM runs them in the primary engine. This is the red proof.' "$([ "$K" != fix ] || echo ' In this fix ticket TA first makes the test catch the reason; TM may name the base as the tests-first commit when the test already fails there.')"
        echo "$t3"; echo "$t4"; [ -n "$FU" ] || echo "$t5"; fi ;;
  esac; echo
  [ -z "$FU" ] || printf 'This ticket follows #%s. This step had its grade at its first ticket, #%s: this one asks no T5, so it has no grade and no sort. The stage'"'"'s grade reads its code.\n\n' "$FU" "$(ffst "$S")"   # 0.26.10.28.10 (R1)
  rowasks
  qdasks; printf '\n\nA decision line beginning analyst due asks for DevAgent'"'"'s test analyst on the cases that could not run.\n\nResults: every report in ViD'"'"'s results format, by name: ViD contract '"$CONTRACT"'.\n\nWork on any branch, from the base above; open one pull request into main whose body begins ticket: #, then this issue'"'"'s number.\n'; }   # v0.26.10.26.7 (R6, W-7): outside the hash (qhash); 0.26.10.29.5 (DP-1 R1): the Decisions paragraph after the Questions one, outside it too
# qhash: what an amendment is owed on; 0.26.10.29.2 (R3): the earlier work lines too. The testing strategy's part M: `## Read this first` when
# the text holds it, but where only what is owed is asked (HB, the newest writing the team has) not when that writing has no such section
# and no item of .vid/plan/later is what puts one there: a ticket already out with neither owes nothing for it
rtf() { [ -z "$1" ] || awk '/^## / { on = ($0 == "## Read this first"); next } on' "$1" 2>/dev/null; }   # no name, no earlier writing: awk would read its caller's input
qhash() { _qr=''; if grep -qx '## Read this first' "$1" && { [ -z "${HB:-}" ] || grep -qx '## Read this first' "$HB" 2>/dev/null || rtf "$1" | grep -qx '\*\(Not\|Also\) shown here\*'; }; then _qr=1; fi
  awk -v RQ="$_qr" '/^## / { s = substr($0, 4); if (s == "Read this first" && RQ != "") print; next } s == "Read this first" && RQ != "" { print; next } s == "Header" && /^- (kind|step|rows|earlier work):/ { print; next } s ~ /^(The step|Rows|Requirements|Decisions|Rules that bear on these rows|Laws|Non-goals|Rows a ruling reached|Grading checklist and records|Golden sets|The stack and hosting)$/' "$1" | git hash-object --stdin | cut -c1-12; }
# regtell (FB-7 C4, GitHub auto): an amendment whose regression list is not the ticket's as it stands says so in its comment, by the rows
# added and left out, one that moved to `## Left to the closes` named apart; GitHub manual's comment names the tests its move changed alone (GM-2 T5)
regtell() { [ -n "$AMW" ] && ! manual || return 0
  awk '/^## / { on = ($0 == "## Regression rows"); next } on && /^- / { print $2 }' ".vid/tw/out/issue-$NUM.md" > "$T/rg0" 2>/dev/null || :; awk '/^- / { print $2 }' "$T/reg" > "$T/rg1"
  _a=$(grep -vxF -f "$T/rg0" "$T/rg1" | paste -sd ' ' -); grep -vxF -f "$T/rg1" "$T/rg0" > "$T/rgl" || :; sed -n 's/^- //p' "$T/lef" > "$T/rgc"; _m=$(grep -xF -f "$T/rgc" "$T/rgl" | paste -sd ' ' -); _l=$(grep -vxF -f "$T/rgc" "$T/rgl" | paste -sd ' ' -)
  [ -z "$_a$_l$_m" ] || printf '\nRows to run again: %s added; %s left out%s.\n' "${_a:-none}" "${_l:-none}" "${_m:+; $_m now left to the closes}" >> "$T/tell"; }
# top (the testing strategy's parts M and K): $T/top, the ticket's `## Read this first`, from the records alone, each part left out when
# empty, the section too. What else applies: the readiness reads' applies lines (.vid/plan/ready) of the ticket's rows, each in its own
# step's record, the newest of a row and text, its text still in the spec. What was open: those rows' findings, each with its settlement,
# the owner's answer in their words; the plan's own (modules) and a mark for a technical design are none of the team's. Not shown here and Also shown here: .vid/plan/later's
# items, the newest of a row and part, of a row the spec still holds: on the row's own ticket where each is shown; on the ticket of the
# step named, and on a fix ticket of a request no test met (its links, `unmet #<n> of <step>`, name that step), what its test must carry, the row's line whole and
# the row among the regression rows; and, under Not shown here, each failure or case of the ticket's rows the owner gave up (`waived:`, planner.sh
# rows), with the answer that gave it up, said once. Facts: DECISIONS.md's lines labelled fact that name a row of the ticket, or in applies-to: a module of
# its step, and ARCHITECTURE.md's Service: and Old data: lines a note of one of those rows (NOTES.md) names (the skeleton's ticket quotes
# them all already). Words of ViD's records go through plainw, so one that holds a path or a command never refuses a ticket
top() { : > "$T/top"; : > "$T/tp"; : > "$T/fex"; : > "$T/fsh"; : > "$T/fgo"; _rf=.vid/plan/ready; [ -s "$_rf" ] || _rf=/dev/null; _lf=.vid/plan/later; [ -s "$_lf" ] || _lf=/dev/null
  awk -F'\t' 'FILENAME == ARGV[1] { W[$1] = 1; next } ($1 in W) && match($11, /(^| · )waived: [^ ]+ A-[0-9]+/) { x = substr($11, RSTART, RLENGTH); sub(/^.*waived: /, "", x); split(x, a, " "); while (match(a[1], /^[[(][0-9]+[])]/)) { print $1 " " substr(a[1], 1, RLENGTH) "\t" a[2]; a[1] = substr(a[1], RLENGTH + 1) } }' "$T/ids" "$T/rows" > "$T/wv"
  # under PRD.md's `detail:` (SPEC-DETAIL-SPEC.md, R7), the cases of the ticket's items that the spec leaves out on purpose: under Not shown here
  : > "$T/lo"; if lod; then
    _is=$(sed -n 's/^\([A-Z][A-Z]*-[0-9][0-9]*\)[[:space:]]*\(AMENDED[[:space:]]*\)\{0,1\}|.*/\1/p' "$T/items" | sort -u); [ -z "$_is" ] || ( cd "$T/lod" && sh "$IVN" notes --left-out $_is ) > "$T/lo" 2> /dev/null || :; fi
  if [ ! -s "$T/lo" ] && [ "$_rf$_lf" = /dev/null/dev/null ] && [ ! -s "$T/wv" ] && ! grep -q '| *label: *fact' "$T/dec" && ! grep -qE '^- (Service|Old data): ' "$T/arch"; then return 0; fi
  [ -f "$T/kid" ] || { awk -F'|' "$TR"' { k = tr($1); if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) k = tr($2); print k }' "$T/inv"; sed -n 's/^\([A-Z][A-Z]*-[0-9][0-9]*\)[[:space:]]*\(AMENDED[[:space:]]*\)\{0,1\}|.*/\1/p' "$T/prd"; sed -n 's/^- \*\*\(D-[0-9]*\)\*\*.*/\1/p' "$T/dec"
    awk '/^```vid-contract/ { b = 1; next } /^```/ { b = 0 } b && sub(/^interface:[ \t]*/, "") { sub(/[ \t\r]+$/, ""); gsub(/[ \t]+/, " "); print }' "$T/arch"; echo ARCHITECTURE; } > "$T/kid"
  for r in $(cat "$T/ids"); do if [ "$K" = step ] || [ "$K" = skeleton ]; then echo "$r $S"; else echo "$r $(stepof "$r")"; fi; done > "$T/rst"
  # a door's draft, its replacements followed as plan.sh's rd_door follows them: landed, or waiting on the owner's yes; declined, or a
  # replacement that leads nowhere, the finding is open
  awk '$1 == "settled" && $4 == "door" { print $5 }' "$_rf" | sort -u | while read -r _d; do _dn=$_d; _dv=' '; while :; do case $_dv in *" $_dn "*) _ds=open; break ;; esac; _dv="$_dv$_dn "; _dx=.vid/decide/drafts/$_dn
      if [ -f "$_dx/landed" ] || grep -qE "^land-landed draft=$_dn( |\$)" .vid/metrics-events 2>/dev/null; then _ds=landed; break; fi
      [ ! -f "$_dx/declined" ] || { _ds=open; break; }
      if [ -f "$_dx/replaced" ]; then _dn=$(head -n 1 "$_dx/replaced" | tr -cd 0-9); [ -n "$_dn" ] || { _ds=open; break; }; continue; fi
      if [ -f "$_dx/base" ]; then _ds=waiting; elif [ "$_dn" = "$_d" ]; then _ds=landed; else _ds=open; fi; break; done; echo "$_d $_ds"; done > "$T/drs"
  awk -v RS1="$T/rst" -v KID="$T/kid" -v ANS=.vid/decide/queue/answers -v DRS="$T/drs" 'function end(x) { gsub(/^[ \t]+|[ \t.]+$/, "", x); return x "." }
    BEGIN { while ((getline l < RS1) > 0) { split(l, x, " "); ST[x[1]] = x[2] } while ((getline l < KID) > 0) KN[l] = 1; while ((getline l < DRS) > 0) { split(l, x, " "); DS[x[1]] = x[2] }
      while ((getline l < ANS) > 0) { split(l, x, "\t"); if (x[2] ~ /^own:/) { A[x[2]] = (x[3] == "-") ? x[4] : x[3]; AB[x[2]] = x[5] } } }
    { w0 = index($0, "|") ? substr($0, index($0, "|") + 1) : ""; sub(/^ /, "", w0) }
    $1 == "applies" { if (ST[$3] != $2) next; h = $0; sub(/ \|.*/, "", h); sub(/^applies [^ ]+ [^ ]+ /, "", h); if (!(h in KN)) next; k = $3 SUBSEP h; if (!(k in AP)) AO[++na] = k; AP[k] = "- " $3 ", " h ": " end(w0); next }
    $1 == "finding" { if ($4 == "modules" || $4 == "design") next; h = $0; sub(/[ \t]*\|.*$/, "", h); n = split(h, w, " "); in_ = 0; ids = ""; for (i = 5; i <= n; i++) { if ((w[i] in ST) && ST[w[i]] == $2) in_ = 1; ids = ids (i == 5 ? "" : w[i] ~ /^\[/ ? " " : ", ") w[i] } if (!in_) next
      k = $2 " " $3; n = split(w0, p, / \| /); t = w0; if ($4 == "number" || $4 == "contradiction") sub(/^[a-z]+ \| /, "", t)
      if ($4 == "number") t = "the spec did not say: " end(t); else if ($4 == "contradiction") t = "two texts did not agree: " end(t)
      else if ($4 == "world") t = "it needs what is not built: " end(p[1] (p[n] == "none" || n < 2 ? "" : ", built by " p[n]))
      else if ($4 == "case") { z = w0; sub(/^.* \| /, "", z); y = substr(w0, 1, length(w0) - length(z) - 3); t = "it names " y ", looked for in " end(z) } else t = "not tried for real yet."
      if (!(k in F)) FO[++nf] = k; F[k] = "- " ids ": " t; next }
    $1 == "settled" { k = $2 " " $3; if ($4 == "question") { Q[k] = $5; H[k] = ""; next } H[k] = $4; RF[k] = $5; HW[k] = w0; next }
    END { for (i = 1; i <= na; i++) print "1\t" AP[AO[i]]
      for (i = 1; i <= nf; i++) { k = FO[i]; o = F[k]; h = H[k]; if (k in Q) { if (!(Q[k] in A)) { if (h == "") h = "asked" } else if (AB[Q[k]] == "owner") o = o " The product owner answered: \"" A[Q[k]] "\"." }
        if (h == "door" && DS[RF[k]] == "open") h = ""
        if (h == "decision") o = o " Settled by " RF[k] ": " end(HW[k]); else if (h == "plan") o = o " Settled by a change of the plan: " end(HW[k]); else if (h == "door") o = o (DS[RF[k]] == "waiting" ? " A change of the spec waits for the product owner" "\047" "s yes: " : " Settled by a change of the spec: ") end(HW[k])
        else if (h == "none") o = o " No change was needed: " end(HW[k]); else if (h == "later") o = o " It is shown elsewhere, as said below: " end(HW[k]); else if (h == "asked") o = o " Asked of the product owner: no answer yet."; else if (o !~ /The product owner answered: /) o = o " Still open."
        print "2\t" o } }' "$_rf" >> "$T/tp"
  _um=''; [ "$K" != fix ] || _um=$(awk -F'\t' -v k="${FIXL:--}" '$1 == "fix" && $2 == k { if ($5 ~ /^unmet /) { gsub(/[,;]/, " ", $5); print " " $5 " " }; exit }' "$T/st")   # the steps whose ticket did not meet it: `unmet #<n> of <step>, …`
  : > "$T/rsp"; { [ "$_lf" = /dev/null ] && [ ! -s "$T/wv" ]; } || awk -F'\t' -v WV="$T/wv" -v INV="$T/inv" -v IDS="$T/ids" -v K="$K" -v S="$S" -v UM="$_um" -v SF="$T/steps" -v HO="$(rtf "${HB:-$([ "$NUM" = pending ] || bw "$NUM")}" | awk '/^\*/ { on = ($0 == "*Also shown here*") } on && /^- / { print $2 " " $3 }' | tr -d ',' | paste -sd '|' -)" -v RG="$T/rsp" -v EXF="$T/fex" -v SHF="$T/fsh" -v GOF="$T/fgo" "$TR"'
    function end(x) { gsub(/^[ \t]+|[ \t.]+$/, "", x); return x "." }
    function words(r, p,   n, f, i, x, q, y) { n = split(L[r], f, "|"); if (p ~ /^\[/) { for (i = 2; i <= n; i++) { x = tr(f[i]); if (index(x, "cases:") == 1 && (q = index(x, p))) { x = substr(x, q + length(p)); sub(/;[ \t]*\[[0-9]+\].*/, "", x); return tr(x) } } return "" }
      for (i = 2; i <= n; i++) if ((q = index(tolower(f[i]), "fails if")) && (y = index(substr(f[i], q), p))) { x = substr(f[i], q + y - 1 + length(p)); sub(/[;,]?[ \t]*(or |and )?\([0-9]+\).*/, "", x); sub(/[ \t;,.]+$/, "", x); return tr(x) } return "" }
    BEGIN { while ((getline l < INV) > 0) { split(l, f, "|"); k = tr(f[1]); if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) k = tr(f[2]); if (!(k in L)) L[k] = l } while ((getline l < SF) > 0) { sub(/\t.*/, "", l); P[l] = 1 } while ((getline l < IDS) > 0) W[l] = 1; m = split(HO, h, "|"); for (i = 1; i <= m; i++) HELD[h[i]] = 1; while ((getline l < WV) > 0) { split(l, f, "\t"); VO[++nv] = f[1]; GV[f[1]] = f[2] } }
    NF >= 4 { r = tr($1); if (!(r in L)) next; x = $2; while (match(x, /\[[0-9]+\]|\([0-9]+\)/)) { p = substr(x, RSTART, RLENGTH); x = substr(x, RSTART + RLENGTH); k = r " " p; if (!(k in T)) O[++n] = k; T[k] = tr($3); SS[k] = tr($4); Y[k] = tr($5) } }
    END { for (i = 1; i <= n; i++) { k = O[i]; split(k, a, " "); r = a[1]; p = a[2]; c = words(r, p); t = "- " r " " p (c == "" ? "" : ", " c) ": " end(Y[k] == "" ? "it cannot be shown in its own step" : Y[k]); st = (T[k] in P) || T[k] !~ /^[A-Z]+-[0-9]+$/
        if ((st && T[k] == S && K ~ /^(step|skeleton)$/ && !(r in W)) || (index(UM, " of " T[k] " ") && (r in W) && SS[k] == "open")) { if (SS[k] != "open" && !(SS[k] == "shown" && (k in HELD))) continue
            print r "\t" p > SHF; num = substr(p, 2, length(p) - 2); printf "4\t%s The name of its test holds %s and %s %s%s.\n4r\t%s\n", t, r, (p ~ /^\[/ ? "case" : "failure"), num, (r in W ? "" : "; " r " is one of this ticket" "\047" "s regression rows"), L[r]; if (!(r in W) && K != "skeleton" && !G[r]++) print r > RG; continue }
        if ((r in W) && SS[k] != "shown") print r "\t" p > EXF
        if (p ~ /^\[/ && SS[k] != "shown" && (SS[k] == "ruled" || !st)) print "-" r p > GOF
        if ((r in W) && !(k in GV)) print "3\t" t (SS[k] == "ruled" ? " The product owner gave it up; it was to be shown " : " Shown ") (st ? "at step " : "by ") T[k] "." }
      for (i = 1; i <= nv; i++) { split(VO[i], a, " "); print a[1] "\t" a[2] > EXF; c = words(a[1], a[2]); print "3\t- " VO[i] (c == "" ? "" : ", " c) ": given up by the product owner, in the answer " GV[VO[i]] "; no test of it is asked." } }' "$_lf" >> "$T/tp"
  if [ -s "$T/rsp" ]; then while IFS= read -r r; do lim "$r" || grep -qxF -- "- $r" "$T/reg" || echo "- $r"; done < "$T/rsp" > "$T/rga"; cat "$T/rga" >> "$T/reg"; fi   # one left to the closes stays there too (STEP-TESTS-SPEC.md, R2): when the item goes, the closes still run it
  awk -F' [|] ' '{ x = $0; sub(/^[^|]*[|][^|]*[|] /, "", x); sub(/[ \t.]+$/, "", x); print "3\t- " $2 ", " x ": left out of the spec on purpose; no test of it is asked." }' "$T/lo" >> "$T/tp"
  # facts, quoted
  awk -F'|' -v IDS="$T/ids" -v MO="$T/stepmods" "$WHOLE"' function nm(s) { gsub(/`/, "", s); gsub(/\./, "/", s); sub(/\/+$/, "", s); return s } BEGIN { while ((getline l < IDS) > 0) W[l] = 1; while ((getline l < MO) > 0) M[l] = 1 }
    { f0 = t = 0; for (i = 2; i <= NF; i++) { x = $i; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x ~ /^label:[ \t]*fact$/) f0 = 1; if (x ~ /^replaced-by:/) next; if (x ~ /^applies-to:/) { sub(/^applies-to:[ \t]*/, "", x); n = split(x, a, /[ ,]+/); for (j = 1; j <= n; j++) if (nm(a[j]) in M) t = 1 } } if (!f0) next
      for (r in W) if (has($0, r)) t = 1; if (t) print "5q\t" $0 }' "$T/dec" >> "$T/tp"
  if [ "$K" != skeleton ] && grep -E '^- (Service|Old data): ' "$T/arch" > "$T/sol"; then git show "$AT:NOTES.md" 2>/dev/null | awk -v IDS="$T/ids" -v SO="$T/sol" "$WHOLE"' BEGIN { while ((getline l < IDS) > 0) W[l] = 1; while ((getline l < SO) > 0) { x = l; sub(/^- (Service|Old data):[ \t]*/, "", x); i = index(x, " — "); if (i) x = substr(x, 1, i - 1); gsub(/`/, "", x); O[++n] = l; KY[n] = tolower(x) } }
      /^[ \t]*N-[0-9]+[ \t]*\|/ { e = $0; if (!match(e, /\|[ \t]*end:/)) next; e = substr(e, RSTART); t = 0; for (r in W) if (has(e, r)) t = 1; if (t) for (i = 1; i <= n; i++) if (has(tolower($0), KY[i])) Y[i] = 1 } END { for (i = 1; i <= n; i++) if (Y[i]) print "5q\t" O[i] }' >> "$T/tp"; fi
  [ -s "$T/tp" ] || return 0
  [ -f "$T/ownw" ] || { git show HEAD:PRD.md 2> /dev/null || :; git show HEAD:INVENTORY.md 2> /dev/null | grep -v '[|][[:space:]]*origin: plan' || :; } | slashw > "$T/ownw"
  grep '^4r	' "$T/tp" | cut -f2- > "$T/r4" || :; { WHY='' rowsec "$T/r4" | grep '^> ' || :; } > "$T/r4q"
  plainw < "$T/tp" | awk -F'\t' -v R4="$T/r4q" 'BEGIN { split("What else applies|What was open, and how it was settled|Not shown here|Also shown here|Facts", L, "|") } { n = substr($1, 1, 1); t = substr($0, length($1) + 2); if ($1 == "4r") { getline t < R4 } else if ($1 == "5q") t = "> " t; B[n] = B[n] t "\n" }
    END { printf "\n## Read this first\n"; for (n = 1; n <= 5; n++) if (B[n] != "") printf "\n*%s*\n\n%s", L[n], B[n] }' > "$T/top"; }
# plainw: lines of `<part> TAB <words>`, each part but the quoted ones (…q, …r) in words a ticket may hold: a pointer into ViD's records and
# a word of lib.sh's list written as everywhere, what the owner chose or said with its value and no quote marks, a mark of code in words (an equals sign that is the product's own stays), and any word check would refuse, or one that looks like a key, left out
plainw() { awk -v OWNF="$T/ownw" "$A1$SHP"' function ref(s) { bad = 1 }
    function own(l,   i, j, x) { l = rw(l, "([Tt]he )?([Pp]roduct )?owner chose:? \"", "the product owner chose: \001"); l = rw(l, "([Tt]he )?([Pp]roduct )?owner: \"", "the product owner: \001")
      while (i = index(l, "\001")) { x = substr(l, i + 1); if (j = index(x, "\"")) x = substr(x, 1, j - 1) substr(x, j + 1); l = substr(l, 1, i - 1) x } return l }
    BEGIN { SET = "`{}<>$\\="; while ((getline x < OWNF) > 0) OWN[x] = 1; split("“ ” ‘ ’ « »", q, " "); for (i in q) TQ[q[i]] = 1 }
    { p = $0; sub(/\t.*/, "", p); if (p ~ /[qr]$/) { print; next } l = substr($0, length(p) + 2); l = profx(unq(own(unptr(l)))); gsub(/`/, "", l); gsub(/>=[ \t]*/, "at least ", l); gsub(/<=[ \t]*/, "at most ", l); gsub(/ -> /, " to ", l); gsub(/ < ?/, " under ", l); gsub(/ > ?/, " over ", l); if (!("=" in OWN)) gsub(/ = /, " is ", l); gsub(/and\/or/, "or", l)
      n = split(l, w, " "); o = ""; for (i = 1; i <= n; i++) { bad = 0; shapes(w[i], 0); x = w[i]; gsub(/[^A-Za-z0-9_+-]/, "", x); if (length(x) >= 20 && x ~ /[0-9]/ && x ~ /[A-Za-z]/ && x !~ /^[0-9a-f-]+$/ || x ~ /^[0-9a-f]+$/ && length(x) >= 32) bad = 1
        if (bad) { e = w[i]; h = ""; while (e ~ /[.,;:)"]$/) { h = substr(e, length(e)) h; e = substr(e, 1, length(e) - 1) } w[i] = ((substr(w[i], 1, 1) == "(" || substr(w[i], 1, 1) == "\"") ? substr(w[i], 1, 1) : "") "(left out)" h } o = o (i > 1 ? " " : "") w[i] }
      print p "\t" o }'; }
# ticket <file>: the ticket of K, S, $T/ids, NUM, BASE, EXP, WHY, FIXL, REACH, RUL and AMW, and its meta
ticket() {
  F=$1; PFX=$(twkey labels-prefix); stepsec "$S"; reqs
  SN=$(awk -F'\t' -v s="$S" '$1 == s { print $2 }' "$T/steps"); [ -n "$SN" ] || SN=$(sed -n 1p "$T/sl" | sed -n 's/.*|[[:space:]]*name:[[:space:]]*\([^|]*[^|[:space:]]\).*/\1/p'); STG=$(awk -F'\t' -v r="$(head -n 1 "$T/ids")" '$1 == r { print $5; exit }' "$T/rows")
  STN=$(git show "$AT:STAGES.md" 2>/dev/null | sed -n "s/^[[:space:]]*STAGE-0*${STG:-x}[[:space:]]*|[[:space:]]*\([^|]*[^|[:space:]]\)[[:space:]]*|.*/\1/p" | head -n 1)
  AO=yes; for r in $(cat "$T/ids"); do owed "$r" || AO=no; done; [ -s "$T/ids" ] || AO=no
  : > "$T/reg"; : > "$T/flt"; : > "$T/lef"; [ "$K" = skeleton ] || lists; top; [ "$K" = skeleton ] || fcases
  case $K in skeleton) TT=Skeleton ;; step) TT=Step; [ -z "$FU" ] || TT=Follow-up ;; fix) TT=Fix ;; *) TT=Reached-rows ;; esac
  {
    printf '# %s ticket %s: %s\n\n## Header\n\n- number: %s\n- kind: %s\n- step: %s\n- stage: %s%s\n- plan: %s\n- base: %s\n- export: %s\n- rows: %s\n' "$TT" "$S" "$SN" "$NUM" "$K" "$S" "${STG:-?}" "${STN:+, $STN}" "$PH" "$BASE" "$EXP" "$(paste -sd ' ' "$T/ids")"
    [ -z "$FU" ] || printf -- '- follows: #%s\n' "$FU"
    earlier   # 0.26.10.29.2 (R3)
    [ -z "$AMW" ] || printf -- '- amended: %s\n' "$AMW"
    [ "$BASE" != none ] || printf '\nThe code repository is empty: start main with your first commit, then work from it.\n'   # v0.26.10.28.2 (R3)
    cat "$T/top"; printf '\n## The step\n\n'; q "$T/sl"; printf '\n## Rows\n\n'; rowsec
    for _r in ${RET:-}; do printf -- '- %s marks: retired; the spec no longer holds this test: it stays listed in this ticket, and nothing is built or run for it\n' "$_r"; done   # GM-3 U4
    printf '\n## Requirements\n\n'; q_ "$T/items"; printf '\nThe answers they cite:\n\n'; q_ "$T/ans"
    printf '\n## Decisions\n\n'; decsec; printf '\n## Rules that bear on these rows\n\n'; q_ "$T/rules"; printf '\n## Laws\n\n'; laws
    awk -F'|' '{ k = $2; gsub(/^[ \t]+|[ \t]+$/, "", k); if (k == "non_goal") print }' "$T/eff" > "$T/ng"; printf '\n## Non-goals\n\n'; q_ "$T/ng"
    if [ "$K" = skeleton ]; then printf '\n## The stack and hosting\n\n'; stack
    else engines; printf '\n## Regression rows\n\n'; if [ -s "$T/reg" ]; then cat "$T/reg"; else echo none; fi; ! two || leftsec; printf '\n## Faulted rows\n\n'; if [ -s "$T/flt" ]; then cat "$T/flt"; else echo none; fi
      fcsay "$T/flt"
      printf '\n## Rows a ruling reached\n\n'; reached; fi
    { git show "$AT:GRADING-CHECKLIST.md" 2>/dev/null || true; } > "$T/gc"; printf '\n## Grading checklist and records\n\n'; q_ "$T/gc"
    awk -F'\t' '$2 == "record" { print $1 }' "$T/rows" | while IFS= read -r r; do rline "$r"; done > "$T/rec"; printf '\nThe records, deliberately not tested:\n\n'; q_ "$T/rec"
    printf '\n## Golden sets\n\n'; awk -F'\t' -v IDS="$T/ids" 'BEGIN { while ((getline l < IDS) > 0) W[l] = 1 } ($1 in W) && $12 != "-" && $12 != "" { print $1 "\t" $12 }' "$T/rows" > "$T/gs"
    if [ -s "$T/gs" ]; then while IFS='	' read -r r g; do printf 'The golden set of %s:\n\n' "$r"; git show "$AT:$g" > "$T/g1" 2>/dev/null || : > "$T/g1"; q_ "$T/g1"; echo; done < "$T/gs"; else echo none; fi
    printf '\n## History\n\n'; hist; [ "$K" = skeleton ] || { printf '\n## Test lessons\n\n'; lessons; }; printf '\n## Known, ruled by the owner\n\n'; known; printf '\n## Further reading\n\n'; reading
    printf '\n## Roles\n\n'; roles; printf '\n## Asks\n\n'; asks
  } > "$T/wf" || exit 1
  # FIX-BATCH-T2 (OW-3): every quoted line's words of lib.sh's list blanked (profx), as the export blanks them: an owner's last quoted
  # reply in their own words, or a law, holding one never refuses the ticket, and never reaches the team. FIX-BATCH-T3 (§7): so are
  # the title's (the step's name, from the plan) and the Header's stage line's (the stage's name, from STAGES.md), unquoted
  awk "$A1"' /^## / { s = substr($0, 4) } /^>/ { $0 = unptr($0); if (isr(s, $0)) $0 = unq($0); $0 = profx($0) } NR == 1 || (s == "Header" && /^- stage: /) { $0 = profx($0) } { print }' "$T/wf" > "$T/a1" || exit 1; put "$F" < "$T/a1" || exit 1   # Amendment 1
  regtell
  { printf 'kind=%s step=%s rows=%s %sreached=%s rulings=%s fix=%s qhash=%s plan=%s base=%s export=%s\n' "$K" "$S" "$(paste -sd , "$T/ids")" "${RET:+retired=$(echo $RET | tr ' ' ,) }" "$(echo $REACH | tr ' ' ,)" "$(echo $RUL | tr ' ' ,)" "${FIXL:--}" "$(qhash "$F")" "$PH" "$BASE" "$EXP"
    inputs   # the commit its quotes were read at and the handed records it was written from, for fresh
    [ -z "$AMW" ] || { printf 'why %s\n' "$AMW"; sed 's/^/tell /' "$T/tell"; }; for r in $(cat "$T/ids"); do printf 'sent %s %s\n' "$r" "$(rhash "$r")"; done; } > "$T/wm" || exit 1; put "${F%.md}.meta" < "$T/wm" || exit 1
}
# 0.26.10.29.2 (R3): earlier, the `- earlier work: ticket #<n>[, pull request #<p>]` lines of the ticket being written: each ticket a
# plan change withdrew, or took rows out of while its pull request was open (the log's `handover <n> pr=<p|-> rows=<…>`, github.sh's),
# one of whose rows this ticket holds and no ticket published or amended since has carried. Its work stays committed on that ticket's
# branch; DevAgent carries forward what still applies. In the hash (qhash), so a ticket written before the handover is owed it;
# no follow-up: it changes neither asks nor title
earlier() { awk -v IDS="$T/ids" -v me="$NUM" "$KV"' BEGIN { while ((getline l < IDS) > 0) W[l] = 1 }
    $1 == "handover" { m = split(kv("rows"), a, ","); for (j = 1; j <= m; j++) if (a[j] in W) { H[$2 SUBSEP a[j]] = 1; P[$2] = kv("pr"); if (!($2 in O)) O[$2] = ++k } next }
    ($1 == "published" || $1 == "amended") && $2 != me { m = split(kv("rows"), a, ","); for (j = 1; j <= m; j++) for (h in H) { split(h, x, SUBSEP); if (x[2] == a[j]) delete H[h] } }
    END { for (h in H) { split(h, x, SUBSEP); E[x[1]] = 1 } for (n in E) { p = P[n]; gsub(/,/, ", pull request #", p); printf "%d\t- earlier work: ticket #%s%s\n", O[n], n, (p != "" && p != "-") ? ", pull request #" p : "" } }' "$T/lg" | sort -n | cut -f2; }
# 0.26.10.29.2 (R3, R11): where <n>, where each row of ticket n's newest writing went, for its withdrawal's comment, one a line:
# `- <row> (<its promise>): <where>` — a known limit; out of the plan; to an open ticket of its step, or one holding it; or back to
# planned, a new ticket of its step to carry it
where_() { L0=$(tk "$1"); [ -n "$L0" ] || ref "#$1 is no ticket TW published"; s0=$(fld "$L0" step)
  for r in $(fld "$L0" rows | tr , ' '); do pr=$(awk -F'\t' -v r="$r" '$1 == r { print $8; exit }' "$T/rows"); s=$(stepof "$r"); m=''
    if lim "$r"; then w='a known limit, or not built in this phase: nothing to build'
    elif [ -z "$s" ]; then w='out of the plan'
    else for x in $(opn); do [ "$x" != "$1" ] || continue; l=$(tk "$x"); k=$(fld "$l" kind)
        if { [ "$(fld "$l" step)" = "$s" ] && { [ "$k" = step ] || [ "$k" = skeleton ]; }; } || fld "$l" rows | tr , '\n' | grep -qxF "$r"; then m=$x; break; fi; done
      if [ -n "$m" ]; then w="to step $s, ticket #$m"; elif [ "$s" = "$s0" ]; then w="stays in step $s: a new ticket of it carries it"; else w="to step $s, back to planned: a new ticket of it carries it"; fi; fi
    printf -- '- %s (%s): %s\n' "$r" "${pr:-no promise}" "$w"; done; }
# slashw: the slash words of stdin, each less its marks, once; and `=` when the text uses it as a sign of the product's own, a key or a button:
# a word by itself, beside a word that says so (or, press, tap …; key after it) or another sign by itself, as in `Enter or =` and `5 + = shows 5`.
# After key, button, sign or type it counts only in marks of its own or before `to`, as in `the equals key (=)` and `type = to send`: `the key = value form` is no key
slashw() { awk "$LONE"'function says(x, y) { x = tolower(lone(x)); return x ~ /^(or|and|then|[-+*\/]|−|×|÷)$/ || x ~ y }
      function bare(x,   c, q) { do { c = x; for (q in TQ) { if (index(x, q) == 1) x = substr(x, length(q) + 1); if (length(x) >= length(q) && substr(x, length(x) - length(q) + 1) == q) x = substr(x, 1, length(x) - length(q)) }
      if (x != "" && substr(x, 1, 1) != "/" && substr(x, 1, 1) ~ /[[:punct:]]/) x = substr(x, 2); if (x != "" && substr(x, length(x)) != "/" && substr(x, length(x)) ~ /[[:punct:]]/) x = substr(x, 1, length(x) - 1) } while (x != c); return x }
      BEGIN { split("“ ” ‘ ’ « »", q, " "); for (i in q) TQ[q[i]] = 1
        VB = "^((press|click|tap|enter|hit)(s|es|ed|ped|ing|ping|ting)?|types|typed|typing)$"; NN = "^(keys?|buttons?|signs?|type)$" }
      { n = split($0, w, /[ \t]+/); for (i = 1; i <= n; i++) if (index(w[i], "/")) { x = bare(w[i]); if (index(x, "/")) print x }
        for (i = 1; i <= n; i++) if (lone(w[i]) == "=" && (says(w[i - 1], VB) || (w[i] != "=" || w[i + 1] == "to") && says(w[i - 1], NN) || says(w[i + 1], NN))) print "=" }' | sort -u; }
# LONE: lone, a word less the marks a sentence puts round it, so a sign that stands by itself is the sign
LONE='function lone(x) { gsub(/^([("`\047]|“|‘|«)+|([).,;:"`\047]|”|’|»)+$/, "", x); return x }
  '
# SHP: bare, a word less its leading and trailing marks; word, the word of a line that holds a mark; shapes, code, a test, a file path or a runner
# command in a line, each a ref (its caller's): check's and wordsck's, the one rule
SHP=$LONE'
    function bare(x,   c, q) { do { c = x; for (q in TQ) { if (index(x, q) == 1) x = substr(x, length(q) + 1); if (length(x) >= length(q) && substr(x, length(x) - length(q) + 1) == q) x = substr(x, 1, length(x) - length(q)) }
      if (x != "" && substr(x, 1, 1) != "/" && substr(x, 1, 1) ~ /[[:punct:]]/) x = substr(x, 2); if (x != "" && substr(x, length(x)) != "/" && substr(x, length(x)) ~ /[[:punct:]]/) x = substr(x, 1, length(x) - 1) } while (x != c); return x }
    function word(l, c,   n, w, i) { n = split(l, w, /[ \t]+/); for (i = 1; i <= n; i++) if (index(w[i], c)) return w[i]; return c }
    # code: whether l holds the mark c as code: anywhere, or, for a sign of the product (OWN), in a word that is not the sign by itself
    function code(l, c,   n, w, i) { if (!index(l, c)) return 0; if (!(c in OWN)) return 1; n = split(l, w, /[ \t]+/); for (i = 1; i <= n; i++) if (index(w[i], c) && lone(w[i]) != c) return 1; return 0 }
    function shapes(l, k,   i, c, u, n, w, x) { for (i = 1; i <= length(SET); i++) { c = substr(SET, i, 1); if (code(l, c)) ref("line " k ": code or a test — " word(l, c)) }
      u = l; gsub(/https?:\/\/[^ \t]*/, "", u); n = split(u, w, /[ \t]+/)
      for (i = 1; i <= n; i++) if (index(w[i], "/")) { x = bare(w[i]); if (!(x in OWN)) { ref("line " k ": a file path — " w[i]); break } }
      for (i = 1; i <= n; i++) { x = w[i]; if (x !~ /@/ && x ~ /(^|[^A-Za-z0-9_-])[a-z0-9_-][a-z0-9_-]+\.[a-z][a-z]?[a-z]?[a-z]?([^A-Za-z0-9]|$)/) ref("line " k ": a file path — " x)
        if (x ~ /^--?[A-Za-z]/) ref("line " k ": a runner command — " x) } }'
# check <file>: one refusal per line into $T/ref (R8)
check() {
  if sed -n '/^## Header/,/^## The/p' "$1" | grep -qx -- '- kind: task'; then tcheck "$1"; return 0; fi   # the DevAgent communication design §4.2
  : > "$T/ref"; parts_ "$1" 0 "$T/pk" > /dev/null 2>> "$T/ref" || true; roles > "$T/roles"; X=$(sed -n 's/^- export: //p' "$1" | head -n 1)
  xpaths "${X:-none}" > "$T/xp" || { : > "$T/xp"; echo "item: the export ${X:-none} is not in .vid/spec.git, so no path of ## Further reading can be checked" >> "$T/ref"; }
  # a slash word the product's own spec holds is no file path: the slash words of the ratified lines the ticket quotes (the step's own
  # line and the plan's shared: line, PL's rows, the owner's known findings and the export's paths apart: those are ViD's words or paths), of PRD.md and of
  # INVENTORY.md at HEAD (PL's rows apart), each less any leading or trailing punctuation mark other than / or typographic quote (letters of any script kept)
  { awk -v QS="|Read this first|The step|Rows|Requirements|Decisions|Rules that bear on these rows|Laws|Non-goals|Faulted rows|Rows a ruling reached|Grading checklist and records|Golden sets|The stack and hosting|" '
      /^## / { sec = substr($0, 4); next } index(QS, "|" sec "|") && /^> / && !(sec == "The step" && /^> [ \t]*(step[ \t]|shared:)/) && !/[|][ \t]*origin: plan/' "$1"
    git show HEAD:PRD.md 2> /dev/null || :; git show HEAD:INVENTORY.md 2> /dev/null | grep -v '[|][[:space:]]*origin: plan' || :; } |
    slashw > "$T/own"
  # FB-3 A1.7, GM M8: the asks of a ticket in GitHub manual ask no grade
  awk -v REF="$T/ref" -v MANT="$(! manual || echo 1)" -v RL="$T/roles" -v XF="$T/xp" -v X="$X" -v OWNF="$T/own" "$A1$SHP"'
    function ref(s) { print s > REF }
    BEGIN { SET = "`{}<>$\\="; QS = "|Read this first|The step|Rows|Requirements|Decisions|Rules that bear on these rows|Laws|Non-goals|Faulted rows|Rows a ruling reached|Grading checklist and records|Golden sets|The stack and hosting|Known, ruled by the owner|Further reading|"
      while ((getline x < RL) > 0) rl = rl x "\n"; while ((getline x < XF) > 0) XP[x] = 1; while ((getline x < OWNF) > 0) OWN[x] = 1; split("“ ” ‘ ’ « »", q, " "); for (i in q) TQ[q[i]] = 1 }
    { l = $0 }
    sec != "Header" && (x = ptr(l)) != "" { ref("line " NR ": a pointer into ViD" "\047" "s records — " x) }
    (x = prof(l)) != "" { ref("line " NR ": profanity — " x) }
    NR == 1 { TL = l; if (l !~ /^# (Skeleton|Step|Follow-up|Fix|Reached-rows) ticket [A-Za-z0-9_.-]+: ./) ref("item: the title is not # <kind> ticket <step>: <its name>"); else { t = l; sub(/^# [A-Za-z-]+ ticket [^:]*: /, "", t); shapes(t, 1) } next }
    /^## / { sec = substr(l, 4); so[++ns] = sec; seen[sec] = 1; next }
    sec != "" && l ~ /[^ \t]/ { body[sec]++ }
    { qd = (index(QS, "|" sec "|") && (l ~ /^> / || l == ">")) }
    sec ~ /^(Rows|Faulted rows|Rows a ruling reached|Regression rows|Left to the closes)$/ && index(l, "owed: prerequisite") { x = (match(l, /[A-Z]+-[0-9]+/) ? substr(l, RSTART, RLENGTH) : "?"); ref("line " NR ": a prerequisite note — " x) }
    isr(sec, l) && unq(l) != l { x = (match(l, /owner chose:? "[^"]*"|owner: "[^"]*"|A: "[^"]*"; /) ? substr(l, RSTART, RLENGTH) : l); ref("line " NR ": an owner quote — " substr(x, 1, 40)) }
    qd && sec == "The step" && l ~ /^> [ \t]*step[ \t]/ { n = split(l, f, "|"); for (i = 2; i <= n; i++) { x = f[i]; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x ~ /^name:/) shapes(x, NR) } }
    qd && sec == "Rows" { n = split(substr(l, 3), f, "|"); a = f[1]; gsub(/^[ \t]+|[ \t]+$/, "", a); if (a !~ /^ROW-/) { a = f[2]; gsub(/^[ \t]+|[ \t]+$/, "", a) } RW[a] = 1
      if (l ~ /[|][ \t]*origin: plan/) for (i = 2; i <= n; i++) { x = f[i]; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x !~ /^(owed|protects|disable|origin):/ && x != "n/a") shapes(x, NR) } }
    !qd { shapes(l, NR) }
    qd && sec == "Further reading" && !(substr(l, 3) in XP) { ref("line " NR ": a path outside the export " X " — " substr(l, 3)) }
    sec == "Further reading" && (index(l, "The spec repository, https://github.com/") == 1 || index(l, "The spec, in the folder https://github.com/") == 1) { srn = 1 }   # GM-4 K13: or the folder
    sec == "Header" && match(l, /^- [a-z]+: /) { k = substr(l, 3, RLENGTH - 4); v = substr(l, RLENGTH + 1); gsub(/[ \t]+$/, "", v); hv[k] = v }
    sec == "Rows" && l ~ /^- [A-Z]+-[0-9]+( failed| could not run there|: no test shows)(:? )[^ ]/ { why++ }
    sec == "Asks" { at = at " " l; if (l ~ /^- T[1-5] /) ask[substr(l, 3, 2)] = 1 }
    sec == "Engines" && l ~ /^- primary: [^ ]/ { prim = 1 }
    sec == "Roles" { rb = rb l "\n" }
    sec == "Rows" && l ~ /^- [A-Z][A-Z0-9]*-[0-9][0-9A-Z-]* marks: retired; / { rtd = 1 }   # GM-3 U4: a test listed retired
    sec == "The stack and hosting" && l ~ /^The (stack|hosting), decided at init:/ { part = substr(l, 5, 5); next }
    sec == "The stack and hosting" && index(l, "What the tests need") == 1 { part = "tests"; next }   # the lead line stack() prints: the quoted lines after it count as neither
    sec == "The stack and hosting" && l ~ /^>/ && l != ">" { sh[part]++ }
    END { K = hv["kind"]; if (K !~ /^(skeleton|step|fix|reached)$/) { ref("item: the header'"'"'s kind is missing, or not skeleton, step, fix or reached"); K = "step" }
      want = "Header|" (("Read this first" in seen) ? "Read this first|" : "") "The step|Rows|Requirements|Decisions|Rules that bear on these rows|Laws|Non-goals|" (K == "skeleton" ? "The stack and hosting" : "Engines|Regression rows|" (("Left to the closes" in seen) ? "Left to the closes|" : "") "Faulted rows|Rows a ruling reached") "|Grading checklist and records|Golden sets|History|" (K == "skeleton" ? "" : "Test lessons|") "Known, ruled by the owner|Further reading|Roles|Asks"
      n = split(want, Wn, "|"); got = ""; for (i = 1; i <= ns; i++) got = got (i > 1 ? "|" : "") so[i]
      for (i = 1; i <= n; i++) { if (!(Wn[i] in seen)) ref("item: the section ## " Wn[i] " is missing"); else if (!body[Wn[i]]) ref("item: the section ## " Wn[i] " is empty") }
      if (got != want) ref("item: the sections are not, in order, " want)
      split("number kind step stage plan base export rows", H, " "); for (i = 1; i <= 8; i++) if (hv[H[i]] == "" && !(H[i] == "rows" && rtd)) ref("item: the header has no " H[i])
      m = split(hv["rows"], R, " "); for (i = 1; i <= m; i++) if (!(R[i] in RW)) ref("item: the row " R[i] " is not quoted in ## Rows")
      if (!srn) ref("item: the further reading does not name the spec repository")
      if (K == "fix" && !why) ref("item: the fix ticket gives no reason its row failed")
      need = (K == "skeleton") ? "T1 T3 T4 T5" : (K == "reached") ? "T1 T3 T4" : ((index(at, "Every row of this ticket is deploy-owed") || index(at, "Its rows could not run on the deployed test site")) ? "T1 T3 T5" : "T1 T2 T3 T4 T5"); if (MANT != "") { sub(/ T5$/, "", need) }   # FB-3 A1.7: in GitHub manual no grade is asked
      FW = hv["follows"]; if (FW != "") { if (K != "step" || FW !~ /^#[0-9]+$/) ref("item: follows: is #<n> on a step ticket alone"); sub(/ T5$/, "", need) }   # 0.26.10.28.10 (R1)
      if ((FW != "") != (substr(TL, 3, 9) == "Follow-up")) ref("item: a follow-up is titled Follow-up ticket and has a follows: line, and only it")
      for (i = 1; i <= 5; i++) { t = "T" i; if (index(need, t) && !ask[t]) ref("item: the asks lack " t); if (!index(need, t) && ask[t]) ref("item: the asks hold " t ", which this ticket must not ask") }
      if (!index(at, "ViD contract '"$CONTRACT"'.")) ref("item: the asks do not name the contract")
      if (!index(at, "its first line beginning Question:")) ref("item: the asks do not give the question channel")
      if (!index(at, "Decisions: the pull request" "\047" "s body holds a section")) ref("item: the asks do not ask for the decisions")   # 0.26.10.29.5 (DP-1 R1): every kind asks for the Decisions section of the pull request
      if (K == "skeleton" && !(index(at, "declares the engines") && index(at, "test environments"))) ref("item: the skeleton ticket does not ask for the engines and the test environments")
      if (K == "skeleton" && (!sh["stack"] || !sh["hosti"])) ref("item: the stack or the hosting is missing")
      if (K != "skeleton" && !prim) ref("item: the engines name no primary")
      gsub(/^\n+|\n+$/, "", rb); gsub(/^\n+|\n+$/, "", rl); if (rb != rl) ref("item: the roles and the independence rules are not ViD'"'"'s, word for word") }' "$1"
}
# --- task tickets (the DevAgent communication design §4) ---
# tparse <key>: the task file read into $T: tl its task line, td its done-when lines, ty its quotes; TSV serves, TKT yes for tooling, TKA the
# pull request it adopts, TJ the key's number, THS the file's hash. A line out of the form, a why not quoted or no done-when line is refused
tparse() { case $1 in t[1-9]*) ;; *) die "a task's key is t<j>, j its number: ${1:-none}" ;; esac; TJ=${1#t}; case $TJ in *[!0-9]*) die "a task's key is t<j>, j its number: $1" ;; esac
  TF=.vid/tw/tasks/$1.md; [ -f "$TF" ] || ref "no task file $TF"; THS=$(git hash-object "$TF" | cut -c1-12); : > "$T/ty"; : > "$T/td"; : > "$T/te"; : > "$T/tv"
  tr -d '\r' < "$TF" | awk -v D="$T" "$TR"' function bad(w) { print "line " NR ": " w > (D "/te") }
    /^[ \t]*$/ { next }
    s == "" && match($0, /^(task|serves|tooling|adopts): */) { k = $0; sub(/:.*/, "", k); if (k in G) bad("a second " k ":"); G[k] = 1; print k "\t" tr(substr($0, RLENGTH + 1)) > (D "/tv"); next }
    tr($0) == "why:" { s = "why"; next } tr($0) == "done when:" { s = "done"; next }
    s == "why" { if ($0 ~ /^>( |$)/) print > (D "/ty"); else bad("a line of why: that is not quoted: it begins > "); next }
    s == "done" { if (match($0, /^- +/) && tr(substr($0, RLENGTH + 1)) != "") print tr(substr($0, RLENGTH + 1)) > (D "/td"); else bad("a line of done when: that does not begin - "); next }
    { bad("it is none of task:, serves:, tooling:, adopts:, why: and done when:") }'
  tv() { sed -n "s/^$1	//p" "$T/tv" | head -n 1; }; tv task > "$T/tl"; TSV=$(tv serves); TKT=$(tv tooling); TKA=$(tv adopts); TKA=${TKA#\#}
  [ -n "$(cat "$T/tl")" ] || echo 'it has no task: line' >> "$T/te"; [ -s "$T/td" ] || echo 'it has no done when: line: a task says how it will be seen done' >> "$T/te"
  printf '%s\n' "$TSV" | grep -Eqx '#[1-9][0-9]*|stage [0-9]+|none' || echo "serves: is #<issue>, stage <N> or none: '$TSV'" >> "$T/te"; case $TKT in ''|yes) ;; *) echo "tooling: is yes, or is left out: '$TKT'" >> "$T/te" ;; esac
  case $TKA in *[!0-9]*) echo "adopts: is #<pull request>: '$TKA'" >> "$T/te" ;; esac; [ ! -s "$T/te" ] || ref "the task file $TF: $(paste -sd ';' "$T/te")"; }
# tstage: the stage of what the task serves: the stage named; an ask's, or of the step it asks about; a ticket's; else none
tstage() { case $TSV in 'stage '*) echo "${TSV#stage }"; return 0 ;; none) echo none; return 0 ;; esac; _tn=${TSV#\#}
  _tx=$(awk -v n="$_tn" "$KV"' $1 == "asked" && $2 == n { v = kv("stage"); if (v == "") v = kv("step") } END { print v }' "$T/lg"); _tx=${_tx#stage-}
  case $_tx in '') _tx=$(sed -n 's/^- stage: \([0-9][0-9]*\).*/\1/p' "$OUT/issue-$_tn.md" 2>/dev/null | head -n 1) ;; *[!0-9]*) _tr=$(srows "$_tx" | head -n 1); _tx=$(awk -F'\t' -v r="$_tr" '$1 == r { print $5; exit }' "$T/rows") ;; esac; echo "${_tx:-none}"; }
# tleave <stage>: exit 0 when a full run is still to come that reads the rows a task leaves: <stage> is one, and no candidate of it or a later one is named,
# in the handed record, which the closes go by, or by its file.
# A task merged after one is named all the same is close-decide.sh taskleft's
tleave() { case $1 in ''|*[!0-9]*) return 1 ;; esac; { sed -n 's/^candidate \([0-9][0-9]*\) .*/\1/p' "$HF"; for _tf in .vid/decide/stage/*/*/named; do [ ! -f "$_tf" ] || { _ts=${_tf%/*/named}; echo "${_ts##*/}"; }; done; } | awk -v n="$1" '$1 >= n + 0 { f = 1 } END { exit f }'; }
# thow: How it is decided, the fixed words of a task, by mode (§4.4, §4.5); the check asks for them word for word. TKA the pull request it adopts
thow() { printf 'ViD decides this ticket as it decides every ticket, from reports alone. The lines under Rows above are its rows: each is shown by a case whose name matches its id.\n\n'
  echo '- T1 (TA): write at least one case for each line, its name matching the line'"'"'s id. TA is never the builder.'
  echo '- The builder'"'"'s job note quotes this ticket whole.'
  # GM M8: in GitHub manual a ticket is decided at a commit of main from the team's own results, its grade ViD's own review
  if manual; then echo '- T3 (TM): the cases pass in your own results at the commit of main you ask about: every line and every regression row, in results files of any name, made by anyone.'
    printf '\nNo grade is asked of you: once every line passes, ViD makes its own review of the ticket, once, from what its merged pull requests changed. Each test it then asks for is a request line of its decision.\n'
  else echo '- T3 (TM): at every head of the pull request, run those cases and every regression row, in each asked engine.'
    echo '- T5 (GR, SR): at the first head alone, GR grades each line against what it says, and SR sorts what the grade leaves, once. No later head has a grade or a sort.'; fi
  printf '\nNo run of failing tests before the code, and no planted fault, is asked. A case corrected later is named on that report'"'"'s retested: line, and its fault is then planted as any row'"'"'s is.\n\n'
  # GM M8: ViD's own review has no sort
  printf 'It is accepted when every regression row and every line reads passing, %s, and the pull request'"'"'s description has its Decisions section; else the decision is not yet, with a line for each thing that is not. Only a failed run stops a task: a grader'"'"'s view goes through the sort.\n\n' "$(if manual; then echo 'ViD'"'"'s review holds nothing'; else echo 'the sort holds nothing'; fi)"
  if [ -n "$TKA" ]; then printf 'Pull request #%s holds this work already: take its branch over, and make the first line of its description ticket: #, then this issue'"'"'s number. Open no second one.\n' "$TKA"   # GM M8: in GitHub manual any number of merges, then one ask on the ticket
  elif manual; then printf 'Work on any branch, from the base above, in as many pull requests into main as you need; the body of each begins ticket: #, then this issue'"'"'s number.\n'
  else printf 'Work on any branch, from the base above; open one pull request into main whose body begins ticket: #, then this issue'"'"'s number.\n'; fi
  # GM M8, as above
  ! manual || printf 'Merge it, push the results at a commit of main, then ask here: a comment on this issue whose first line is vid: decide, then that commit'"'"'s full id.\n'
  qdasks; printf '\n\nResults: every report in ViD'"'"'s results format, by name: ViD contract '"$CONTRACT"'.\n'; }
# tticket <file>: the task's ticket, of NUM, BASE, EXP, AMW and TTO (the DevAgent it goes to, - none), and its meta. $T/tell an amendment's lines
tticket() { F=$1; PFX=$(twkey labels-prefix); TST=$(tstage); WHY=''
  { awk "$A1"' { print profx($0) }' "$T/tl" | { IFS= read -r _tl; printf '# Task ticket t%s: %s\n\n## Header\n\n- number: %s\n- kind: task\n- step: none\n- stage: %s\n- plan: %s\n- base: %s\n- export: %s\n- rows: none\n- serves: %s\n' "$TJ" "$_tl" "$NUM" "$TST" "$PH" "$BASE" "$EXP" "$TSV"; }
    [ -z "$TKT" ] || echo '- tooling: yes'; [ -z "$TKA" ] || echo "- adopts: #$TKA"; [ -z "$AMW" ] || printf -- '- amended: %s\n' "$AMW"
    printf '\n## The task\n\n'; awk "$A1"' { print profx($0) }' "$T/tl"; printf '\n## Why\n\n'; if [ -s "$T/ty" ]; then awk "$A1"' { print profx(unptr($0)) }' "$T/ty"; else echo none; fi
    printf '\n## Rows\n\n'; awk -v j="$TJ" '{ print "> TASK-" j "-" NR " | " $0; print "- TASK-" j "-" NR " marks: none" }' "$T/td"
    engines; printf '\n## Regression rows\n\n'
    # its rows by the rule of a quick check alone, the others, and one red since it was accepted, left to the stage's full run; one list, whole, where no such run is sure to come (tleave)
    : > "$T/lef"; _tv=''; ! two || { _tv=1; ! tleave "$TST" || { _tv=2; slows; }; }
    awk -F'\t' -v ST="$T/st" -v LF="$([ "$_tv" != 2 ] || echo "$T/lef")" -v OV="$T/over" 'BEGIN { while ((getline l < ST) > 0) { split(l, a, "\t"); if (a[1] == "rs") { S[a[2]] = a[3]; F[a[2]] = a[4] } } while (LF != "" && (getline l < OV) > 0) { split(l, a, "\t"); SL[a[1]] = 1 } while (LF != "" && (getline l < ".vid/decide/record") > 0) REC[l] = 1 }
      { rd = ((S[$1] == "failing" || S[$1] == "held") && ($1 in REC)) } $2 == "row" && (S[$1] == "accepted" || S[$1] == "accepted-by-ruling" || rd) && $6 !~ /^(limit|later|record)$/ && $7 !~ /(^| )(owed-[a-z]+|seam)( |$)/ { if (!rd && (LF == "" || ((" " $7 " " ~ / rule / || (" " $7 " " ~ / protection / && F[$1] == "fp")) && !($1 in SL)))) { print "- " $1; n++ } else print "- " $1 > LF } END { if (!n) print "none" }' "$T/rows"
    [ -z "$_tv" ] || leftsec
    printf '\n## How it is decided\n\n'; thow; printf '\n## Further reading\n\n'; reading; } > "$T/wf" || exit 1
  put "$F" < "$T/wf" || exit 1
  { printf 'kind=task key=t%s serves=%s to=%s %s%shash=%s plan=%s base=%s export=%s\n' "$TJ" "$(printf %s "$TSV" | tr ' ' -)" "$TTO" "${TKT:+tooling=yes }" "${TKA:+adopts=$TKA }" "$THS" "$PH" "$BASE" "$EXP"; inputs
    [ -z "$AMW" ] || { printf 'why %s\n' "$AMW"; sed 's/^/tell /' "$T/tell"; }; } > "$T/wm" || exit 1; put "${F%.md}.meta" < "$T/wm" || exit 1; }
# tkey <key>: the newest ticket published from the task file <key>, or nothing
tkey() { awk -v k="key=$1" '$1 == "published" && $3 == "kind=task" && $4 == k { n = $2 } END { print n }' "$T/lg"; }
# tamend <n>: open task n written again from its file: each done-when line added, changed or taken out since its last writing in $T/tell, in the
# words an amendment's comment has in each mode. A file that did not change is refused: nothing else a task holds owes an amendment
tamend() { L=$(tk "$1"); opnt | grep -qx "$1" || ref "#$1 is not open: a merged or closed ticket is never changed; what it lacks goes out as a new task"
  NUM=$1; BASE=$(fld "$L" base); TTO=$(fld "$L" to); _tk=$(fld "$L" key); tparse "$_tk"; [ "$THS" != "$(fld "$L" hash)" ] || ref "the task file $TF has not changed since #$1 was last written: change it first"
  sed -n 's/^> \(TASK-[0-9-]*\) | /\1	/p' "$OUT/issue-$1.md" > "$T/t0" 2>/dev/null || :; awk -v j="$TJ" '{ print "TASK-" j "-" NR "\t" $0 }' "$T/td" > "$T/t1"
  # GM-2 T5: each mode's words for an amendment, as every ticket's
  if manual; then AMW=${AMC:-the owner\'s amendment}; _tw='restated'; _to='taken out'; else AMW=${AMC:-as its own words changed}; _tw=changed; _to=removed; fi
  awk -F'\t' -v C="$_tw" -v X="$_to" 'FILENAME == ARGV[1] { O[$1] = $2; o[++n] = $1; next } { N[$1] = 1; if (!($1 in O)) print "- added: " $1 " (" $2 ")"; else if (O[$1] != $2) print "- " C ": " $1 " (" $2 ")" }
    END { for (i = 1; i <= n; i++) if (!(o[i] in N)) print "- " X ": " o[i] " (" O[o[i]] ")" }' "$T/t0" "$T/t1" > "$T/tell"; }
# tcheck <file>: check's one refusal a line of a task's ticket: its title, header, sections in order and TASK- rows; no code, test, file path or
# runner command in its own words; a pointer into ViD's records, or a word of lib.sh's list, anywhere; its fixed words ViD's own
tcheck() { : > "$T/ref"; parts_ "$1" 0 "$T/pk" > /dev/null 2>> "$T/ref" || true; PFX=$(twkey labels-prefix); TKA=$(sed -n 's/^- adopts: #//p' "$1" | head -n 1); thow > "$T/th"; X=$(sed -n 's/^- export: //p' "$1" | head -n 1)
  xpaths "${X:-none}" > "$T/xp" || { : > "$T/xp"; echo "item: the export ${X:-none} is not in .vid/spec.git, so no path of ## Further reading can be checked" >> "$T/ref"; }
  { git show HEAD:PRD.md 2> /dev/null || :; git show HEAD:INVENTORY.md 2> /dev/null | grep -v '[|][[:space:]]*origin: plan' || :; } | slashw > "$T/own"
  awk -v REF="$T/ref" -v TH="$T/th" -v XF="$T/xp" -v X="$X" -v OWNF="$T/own" "$A1$SHP"'
    function ref(s) { print s > REF }
    BEGIN { SET = "`{}<>$\\="; while ((getline x < TH) > 0) th = th x "\n"; while ((getline x < XF) > 0) XP[x] = 1; while ((getline x < OWNF) > 0) OWN[x] = 1; split("“ ” ‘ ’ « »", q, " "); for (i in q) TQ[q[i]] = 1 }
    { l = $0 } sec != "Header" && (x = ptr(l)) != "" { ref("line " NR ": a pointer into ViD" "\047" "s records — " x) } (x = prof(l)) != "" { ref("line " NR ": profanity — " x) }
    NR == 1 { if (l !~ /^# Task ticket t[0-9]+: ./) ref("item: the title is not # Task ticket <key>: <its task>"); else { t = l; sub(/^# Task ticket [^:]*: /, "", t); shapes(t, 1) } next }
    /^## / { sec = substr(l, 4); got = got (got == "" ? "" : "|") sec; next }
    sec != "" && l ~ /[^ \t]/ { body[sec]++ }
    sec == "Header" && match(l, /^- [a-z]+: /) { k = substr(l, 3, RLENGTH - 4); v = substr(l, RLENGTH + 1); gsub(/[ \t]+$/, "", v); hv[k] = v; next }
    sec == "How it is decided" { hb = hb l "\n"; next }
    sec == "Rows" && l ~ /^> / { if (match(l, /^> TASK-[0-9]+-[0-9]+ [|] /)) { nr++; shapes(substr(l, RLENGTH + 1), NR) } else ref("line " NR ": a row that is no TASK- line"); next }
    sec == "Why" && (l ~ /^> / || l == ">") { next }
    sec == "Further reading" && l ~ /^> / { if (!(substr(l, 3) in XP)) ref("line " NR ": a path outside the export " X " — " substr(l, 3)); next }
    sec == "Further reading" && (index(l, "The spec repository, https://github.com/") == 1 || index(l, "The spec, in the folder https://github.com/") == 1) { srn = 1 }
    sec == "Engines" && l ~ /^- primary: [^ ]/ { prim = 1 }
    { shapes(l, NR) }
    END { want = "Header|The task|Why|Rows|Engines|Regression rows|" (("Left to the closes" in body) ? "Left to the closes|" : "") "How it is decided|Further reading"; n = split(want, W, "|"); if (got != want) ref("item: the sections are not, in order, " want)
      for (i = 1; i <= n; i++) if (!body[W[i]]) ref("item: the section ## " W[i] " is missing or empty")
      m = split("number step stage plan base export rows serves", H, " "); for (i = 1; i <= m; i++) if (hv[H[i]] == "") ref("item: the header has no " H[i])
      if (hv["step"] != "none" || hv["rows"] != "none") ref("item: a task has step: none and rows: none"); if (hv["serves"] !~ /^(#[0-9]+|stage [0-9]+|none)$/) ref("item: serves: is #<issue>, stage <N> or none")
      if (("tooling" in hv) && hv["tooling"] != "yes") ref("item: tooling: is yes"); if (("adopts" in hv) && hv["adopts"] !~ /^#[0-9]+$/) ref("item: adopts: is #<pull request>")
      if (!nr) ref("item: it has no done-when line"); if (!prim) ref("item: the engines name no primary"); if (!srn) ref("item: the further reading does not name the spec repository")
      gsub(/^\n+|\n+$/, "", hb); gsub(/^\n+|\n+$/, "", th); if (hb != th) ref("item: How it is decided is not ViD" "\047" "s, word for word") }' "$1"; }
# wordsck <file> (the DevAgent communication design §3.1): ViD's own words to the dev side outside a ticket, a message's: one refusal a line into
# $T/ref, by check's own shapes, a slash word of PRD.md or INVENTORY.md at HEAD no path; a quoted line (`> `) may name a path, and no line
# may point into ViD's records
wordsck() { : > "$T/ref"; { git show HEAD:PRD.md 2> /dev/null || :; git show HEAD:INVENTORY.md 2> /dev/null | grep -v '[|][[:space:]]*origin: plan' || :; } | slashw > "$T/own"
  awk -v REF="$T/ref" -v OWNF="$T/own" "$A1$SHP"'
    function ref(s) { print s > REF }
    BEGIN { SET = "`{}<>$\\="; while ((getline x < OWNF) > 0) OWN[x] = 1; split("“ ” ‘ ’ « »", q, " "); for (i in q) TQ[q[i]] = 1 }
    (x = ptr($0)) != "" { ref("line " NR ": a pointer into ViD" "\047" "s records — " x) } (x = prof($0)) != "" { ref("line " NR ": profanity — " x) }
    /[^ \t\r]/ { n++ } !/^> / && $0 != ">" { shapes($0, NR) } END { if (!n) ref("item: it has no words") }' "$1"; }
# parts_ <file> <issue> <dir>: the parts' paths (ticket.sh's packer: sections whole where they fit, a larger one at
# line boundaries), each at most 60,000 bytes with its first line naming it
parts_() {
  mkdir -p "$3"; rm -f "$3"/part-*.md; H=$(git hash-object "$1" | cut -c1-12); BUD=$((LIM - $(printf 'Ticket #%s, part 99 of 99, writing %s.\n\n' "$2" "$H" | wc -c) - 8))
  awk -v bud="$BUD" '{ L[NR] = length($0) + 1; if ($0 ~ /^## /) S[NR] = 1 }
    END { ns = 0; st[++ns] = 1; for (i = 2; i <= NR; i++) if (S[i]) st[++ns] = i; st[ns + 1] = NR + 1; from = 1; size = 0
      for (k = 1; k <= ns; k++) { a = st[k]; b = st[k + 1] - 1; z = 0; for (i = a; i <= b; i++) z += L[i]
        if (size + z <= bud) { size += z; continue } if (size > 0) { print from "\t" a - 1; from = a; size = 0 } if (z <= bud) { size = z; continue }
        for (i = a; i <= b; i++) { if (L[i] > bud) { print "LINE\t" i; exit 1 } if (size + L[i] > bud) { print from "\t" i - 1; from = i; size = 0 } size += L[i] } }
      if (NR >= from) print from "\t" NR }' "$1" > "$3/ranges" || { echo "item: line $(sed -n 's/^LINE.//p' "$3/ranges") is longer than a part of 60,000 bytes can hold" >&2; return 1; }
  NP=$(grep -c . "$3/ranges"); k=0
  while IFS='	' read -r a b; do k=$((k + 1)); o=$3/part-$k.md; { printf 'Ticket #%s, part %s of %s, writing %s.\n\n' "$2" "$k" "$NP" "$H"; sed -n "${a},${b}p" "$1"; } > "$o"
    [ "$(wc -c < "$o")" -le "$LIM" ] || { echo "item: part $k is over 60,000 bytes" >&2; return 1; }; printf '%s\n' "$o"; done < "$3/ranges"; }
# the open tickets' rows; listed <key>: every value a published or amended line gives the key; unruled: each ruling (a
# handed reached line, by its line) no ticket but a withdrawn one has listed, `<line>\t<row>`; pendreach: REACH and RUL, those
# rulings' rows in no open ticket and no known limit, and the rulings
# v0.26.10.25.5 (R4): pubt <n>, ticket n's first publication; stl <n>, the ids landed after it (.vid/decide/landed), never in it;
# lnew <step>, the step's landed rows no ticket published since their landing holds, known limits apart
# by the log's order, a landing's `landed … ids=` line (checks/land.sh) against each ticket's `published` line, never by the second
# GM-3 U4 (GM M5): in GitHub manual a test landed after a ticket was published stays in it, restated, or is added by a top-up: no
# landed id leaves a ticket, and one no ticket ever held is mnew's (stl and lnew read nothing there)
# lib.sh landf: a disputed criterion loosened stays in its open ticket, restated by its amendment; its ticket merged before that, its step owes it as any other
stl() { ! manual || return 0; awk -v n="$1" -v F="$T/lg" "$LANDF"'BEGIN { landf(n, F, S); for (r in S) if (S[r] == "gone") print r }' | sort -u; }
lwait() { for _n in $(opn); do mgd "$_n" || awk -v n="$_n" -v F="$T/lg" "$LANDF"'BEGIN { landf(n, F, S); for (r in S) if (S[r] == "wait") print r }'; done; }
lnew() { ! manual || return 0; srows "$1" > "$T/lr"; [ -s "$T/lr" ] || return 0   # GM M5, as stl
  awk -v LR="$T/lr" 'BEGIN { while ((getline l < LR) > 0) W[l] = 1 }
    $1 == "landed" { for (i = 2; i <= NF; i++) if ($i ~ /^ids=/) { m = split(substr($i, 5), a, ","); for (j = 1; j <= m; j++) if (a[j] in W) { L[a[j]] = 1; delete G[a[j]] } } }
    $1 == "published" || $1 == "amended" { for (i = 3; i <= NF; i++) if ($i ~ (($1 == "published") ? "^rows=" : "^restated=")) { m = split(substr($i, index($i, "=") + 1), a, ","); for (j = 1; j <= m; j++) if (a[j] in L) G[a[j]] = 1 } }
    END { for (r in L) if (!(r in G)) print r }' "$(lgof "$1")" > "$T/ln"; [ -s "$T/ln" ] || return 0; lwait > "$T/lw"
  grep -vxF -f "$T/lw" "$T/ln" | while read -r r; do lim "$r" || echo "$r"; done | sort; }
# GM M5, GM-3 U4: in GitHub manual stl reads nothing, so the open tickets' rows are one pass over the log (R12-SPEED part A)
openrows() { if manual; then opn | awk "$KV"' FILENAME == ARGV[1] { if (!($1 in O)) { O[$1] = 1; K[++n] = $1 } next } ($1 == "published" || $1 == "amended") && ($2 in O) { L[$2] = $0 }
      END { for (i = 1; i <= n; i++) { $0 = L[K[i]]; m = split(kv("rows"), a, ","); for (j = 1; j <= m; j++) if (a[j] !~ /^-*$/) print a[j] } }' - "$T/lg" | sort -u; return 0; fi
  for n in $(opn); do stl "$n" > "$T/sl.$n"; fld "$(tk "$n")" rows | tr , '\n' | grep -vxF -f "$T/sl.$n" || true; done | grep -v '^-*$' | sort -u; }
openrows_acc() { cp "$T/vwc" "$T/vwc0"; awk '{ print $2 }' .vid/decide/accepted-at >> "$T/vwc" 2>/dev/null || :; ( VID_WRITER_CLOSED=1; openrows ); cp "$T/vwc0" "$T/vwc"; }
# 0.26.10.29.2 (R4): listed reads the closed-outside log, so a fix line or a ruling a ticket closed outside carried is owed a new ticket,
# whatever its kind and stage; its rows accepted on that ticket's unmerged pull request go out too (known limits left out, lim)
listed() { awk "$KV"' $1 == "published" || $1 == "amended" { print kv(k) }' k="$1" "$T/lgc" | tr , '\n' | grep -v '^-*$' | sort -u; }
# unruled reads the rulings from the whole log less every ticket a `withdrawn` line names, whatever the withdrawal, so a ruling only a
# withdrawn ticket carried goes out again ($T/lgc stays the rows' log); pendreach leaves out the rows lim reads as known limits
unruled() { awk "$KV"' $1 == "withdrawn" { W[$2] = 1; next } $1 == "published" || $1 == "amended" { N[++n] = $2; V[n] = kv("rulings") }
    END { for (i = 1; i <= n; i++) if (!(N[i] in W)) print V[i] }' "$T/lg" | tr , '\n' | grep -v '^-*$' | sort -u > "$T/lu"; awk -F'\t' -v LU="$T/lu" 'BEGIN { while ((getline l < LU) > 0) D[l] = 1 } $1 == "reached" && !($4 in D) { print $4 "\t" $2 }' "$T/st"; }
pendreach() { openrows > "$T/or"; unruled | awk -F'\t' -v OR="$T/or" 'BEGIN { while ((getline l < OR) > 0) O[l] = 1 } !($2 in O)' > "$T/pr0"
  while IFS='	' read -r _rl _rr; do lim "$_rr" || printf '%s\t%s\n' "$_rl" "$_rr"; done < "$T/pr0" > "$T/pr"
  REACH=$(cut -f2 "$T/pr" | awk '!s[$0]++' | paste -sd ' ' -); RUL=$(cut -f1 "$T/pr" | paste -sd ' ' -); }
stepof() { awk -F'\t' -v r="$1" '{ n = split($5, a, " "); for (i = 1; i <= n; i++) if (a[i] == r) { print $1; exit } }' "$T/steps"; }
# sopen <step>: an open ticket of the step; fup <step> [<n>]: the step's newest step or skeleton ticket published (before
# ticket n) and not withdrawn, by the step's log — the ticket a new step ticket follows, or nothing (0.26.10.28.10, R1)
sopen() { for _n in $(opn); do [ "$(fld "$(tk "$_n")" step)" = "$1" ] && ! mgd "$_n" && return 0; done; return 1; }
# mgd <n>: ticket n's pull request merged, as ViD recorded it (merges, merged-prs) or the round's read says, so a sync not yet taken
# keeps no merged ticket open (the close's owed asks due before next syncs)
mgd() { awk -F'\t' -v n="$1" -v M=.vid/decide/merged-prs 'BEGIN { while ((getline l < M) > 0) m[l] = 1 } $2 == n && ($1 in m) { f = 1 } END { exit !f }' .vid/decide/merges 2>/dev/null && return 0
  ! manual || return 1   # GM-4 K1 (E4): in GitHub manual a merge is ViD's record alone, so a unit's merge naming its ticket is never the ticket's
  awk -F'\t' -v n="$1" '$1 == "merged" && $3 == n { f = 1 } END { exit !f }' .vid/round/read 2>/dev/null; }
fup() { awk "$KV"' $1 == "published" && $2 == n { exit } $1 == "published" && kv("step") == s && kv("kind") ~ /^(step|skeleton)$/ { P[$2] = 1 }
    $1 == "withdrawn" { delete P[$2] } END { m = ""; for (x in P) if (m == "" || x + 0 > m + 0) m = x; print m }' s="$1" n="${2:-}" "$(lgof "$1")"; }
# ffst <step>: the step's first step or skeleton ticket not withdrawn, the one its grade was at (0.26.10.28.10)
ffst() { awk "$KV"' $1 == "published" && kv("step") == s && kv("kind") ~ /^(step|skeleton)$/ { P[$2] = 1 } $1 == "withdrawn" { delete P[$2] }
    END { m = ""; for (x in P) if (m == "" || x + 0 < m + 0) m = x; print m }' s="$1" "$(lgof "$1")"; }
# newset <kind> <arg>: a new ticket's K, S, $T/ids, NUM, BASE (the newest sync's main), WHY, FIXL, REACH, RUL, FU
newset() {
  NUM=pending; AMW=''; RET=''; WHY=''; FIXL=''; FU=''; BASE=$(awk "$KV"' $1 == "sync" { v = kv("main") } END { print v }' "$T/lg"); pendreach
  case "$1" in
    skeleton) K=skeleton; S=$(awk -F'\t' '$6 == "skeleton" { print $1; exit }' "$T/steps"); [ -n "$S" ] || ref 'the plan has no skeleton step'; srows "$S" | grep -vxF -f "$T/wait" > "$T/ids" || :; [ -s "$T/ids" ] || ref "$S has no row to send: it waits for the owner's answer ($(waits "$S"))"; REACH=''; RUL=''
      # GM-3 U4: in GitHub manual, once the skeleton's step has a ticket, what it is owed is a follow-up step
      # ticket of that step holding exactly its reset or reached tests and those no ticket held (mfollow), as for any step
      if manual && [ -n "$(fup "$S")" ]; then K=step; mfollow "$S" > "$T/ids"; [ -s "$T/ids" ] || ref "$S, the skeleton's step, has no reset or reached test of a closed ticket to send"; FU=$(fup "$S"); fi ;;
    step) K=step; S=$2; awk -F'\t' -v s="$S" '$1 == s { f = 1 } END { exit !f }' "$T/steps" || ref "${S:-(none)} is no step of the recorded plan"
      lnew "$S" > "$T/ln"; SO=$(for n in $(opn); do [ "$(fld "$(tk "$n")" step)" != "$S" ] || echo "$n"; done)
      [ "$(awk -F'\t' -v s="$S" '$1 == s { print $6 }' "$T/steps")" != skeleton ] || [ -s "$T/ln" ] || { manual && [ -n "$(fup "$S")" ]; } || ref "$S is the skeleton: write skeleton"   # GM-3 U4 (GM M5): the skeleton's follow-up
      if [ -s "$T/ln" ] && { [ -n "$SO" ] || [ "$(awk -F'\t' -v s="$S" '$1 == s { print $6 }' "$T/steps")" = skeleton ]; }; then srows "$S" | grep -xF -f "$T/ln" > "$T/ids"   # R4: its own ticket, beside the open one; FB-7 C4: in the plan's order, as an amendment writes it
      elif manual && [ -n "$(fup "$S")" ]; then mfollow "$S" > "$T/ids"   # GM-3 U4: a follow-up holds exactly the closed tickets' reset or reached rows, and those no ticket held
      else openrows > "$T/or"; srows "$S" | while IFS= read -r r; do lim "$r" || grep -qxF "$r" "$T/or" || [ "$(sentin "$r" "$S")" = "$(rhash "$r")" ] || echo "$r"; done > "$T/ids"; fi
      [ -s "$T/ids" ] || ref "$S has no row to send: each is a known limit, in an open ticket, or sent unchanged$([ -z "$(waits "$S")" ] || echo ", or waits for the owner's answer ($(waits "$S"))")"; FU=$(fup "$S") ;;
    fix) K=fix; R=${2:-}; isrow() { awk -F'\t' -v r="$1" '$1 == r && $2 == "row" { f = 1 } END { exit !f }' "$T/rows"; }
      case $R in *[!0-9]*|'') isrow "$R" || ref "${R:-(none)} is no row of the inventory"; ! lim "$R" || ref "$R is a known limit, a later-phase row, a record or a row that waits for the owner's answer: it gets no fix ticket" ;; esac
      openrows > "$T/or"; listed fix > "$T/lf"; FL=$(awk -F'\t' -v a="$R" -v LF="$T/lf" 'BEGIN { while ((getline l < LF) > 0) D[l] = 1 } $1 == "fix" && !($2 in D) && ($2 == a || index("," $3 ",", "," a ",")) { print $2 "\t" $3 "\t" $4 "\t" $5; exit }' "$T/st")
      [ -n "$FL" ] || ref "no fix ask for $R waits in .vid/tw/handed"; IFS='	' read -r FIXL RS WHY LK <<EOF
$FL
EOF
      # part O, GM-4 K3: in GitHub manual an accepted ticket stays open until its step closes and reads as closed to the writer, so it
      # holds back no line of what it did not show
      case $LK in 'unmet #'*) ! manual || openrows_acc > "$T/or" ;; esac
      for r in $(printf '%s' "$RS" | tr , ' '); do isrow "$r" || ref "$r is no row of the inventory"; lim "$r" && continue; ! grep -qxF "$r" "$T/or" || ref "$r is in an open ticket: FX fixes it in that pull request"; echo "$r"; done > "$T/ids"
      [ -s "$T/ids" ] || ref "every row of the fix ask $FIXL is a known limit: it owes nothing"
      S=$(printf '%s' "$LK" | sed -n -e 's/.*close #[0-9]* of \([^ :,]*\).*/\1/p' -e 's/^unmet #[0-9]* of \([^ :,]*\).*/\1/p'); [ -n "$S" ] || S=$(stepof "$(head -n 1 "$T/ids")") ;;
    reached) K=reached; [ -n "$REACH" ] || ref 'no row a ruling reached waits'; printf '%s\n' $REACH > "$T/ids"; S=$(stepof "$(head -n 1 "$T/ids")") ;;
    *) die 'usage — sh checks/writer.sh write skeleton | step <S> | fix <key|row> | reached | task <key> [--to <token|->] | amend <n>' ;;
  esac
  [ -n "$S" ] && started "$S" || ref "step ${S:-(none)} was never admitted (no step-start event): sh checks/plan.sh start ${S:-<step>}"; }
# amendset <n>: open ticket n written again — its kind, step, base and number; a step's rows as the plan now holds them
# (its rows still in the step, and the step's rows no ticket of it has held; BL-B1 R1, in GitHub manual: neither accepted, and
# only in the step's newest open step or skeleton ticket); the reached rows and rulings it lists, and
# those of its rows an unlisted ruling reached; AMW names each plan change after its last writing's plan that changed
# its step's rows, else the export
amendset() {
  L=$(tk "$1"); [ -n "$L" ] || ref "#$1 is no ticket TW published"; opn | grep -qx "$1" || ref "#$1 is not open: a merged or closed ticket is never changed; what it lacks goes out as a task ticket (tw-hand task) or a fix"
  NUM=$1; RET=''; K=$(fld "$L" kind); S=$(fld "$L" step); BASE=$(fld "$L" base); FIXL=$(fld "$L" fix); [ "$FIXL" != - ] || FIXL=''; LD=''
  FU=''; [ "$K" != step ] || FU=$(fup "$S" "$1")
  [ "$BASE" != none ] || { _b=$(awk "$KV"' $1 == "sync" { v = kv("main") } END { print v }' "$T/lg"); case $_b in ''|*[!0-9a-f]*) ;; *) BASE=$_b ;; esac; }   # v0.26.10.28.2 (R3): main started since
  stl "$1" > "$T/st1"; fld "$L" rows | tr , '\n' | grep -vxF -f "$T/st1" > "$T/ids0" || true   # R4: a landed id leaves a ticket published before its landing
  if [ "$K" = step ] || [ "$K" = skeleton ]; then srows "$S" > "$T/sr"
    # BL-B1 R1 (F-48; GM-2 T6, GM M5): in GitHub manual, one rule with the re-plan's top-up: a row goes in only when no ticket of the step held it
    # (the log read as lgof reads it) and the handed record does not hold it accepted, and only into the step's newest open step or
    # skeleton ticket; GitHub auto's rule stands
    if manual; then rowsof "$S" "$(lgof "$S")" > "$T/all"; [ "$1" = "$(newst "$S")" ] || cp "$T/sr" "$T/all"; else rowsof "$S" > "$T/all"; fi
    { grep -xF -f "$T/sr" "$T/ids0" || true; grep -vxF -f "$T/all" "$T/sr" | grep -vxF -f "$T/st1" | while IFS= read -r r; do lim "$r" || { manual && acc "$r"; } || echo "$r"; done; } > "$T/keep"   # GM M5: a row the handed record holds accepted stays out
    grep -xF -f "$T/keep" "$T/sr" > "$T/ids" || true
  else # 0.26.10.29.2 (R11): a fix or reached ticket drops the rows a plan change moved out of the step that held them at its last
    # writing (or into no step), amended and told; the step that now holds them owes them, with R3's `- earlier work:` line
    if [ -f ".vid/plans/$(fld "$L" plan).plan" ]; then awk "$TR$SP" ".vid/plans/$(fld "$L" plan).plan" > "$T/steps0"
      while IFS= read -r r; do [ "$(awk -F'\t' -v r="$r" '{ n = split($5, a, " "); for (i = 1; i <= n; i++) if (a[i] == r) { print $1; exit } }' "$T/steps0")" = "$(stepof "$r")" ] && echo "$r"; done < "$T/ids0" > "$T/ids1" || true; cat "$T/ids1" > "$T/ids0"; fi
    while IFS= read -r r; do lim "$r" || echo "$r"; done < "$T/ids0" > "$T/ids"   # 0.26.10.28.6 (R2): a fix ticket drops its rows ruled known limits
    [ -s "$T/ids" ] || [ ! -s "$T/ids0" ] || { echo "ViD writer: refused — every row of #$1 is a known limit: it is withdrawn while no pull request names it (sh checks/github.sh tw-close $1), and merges as it is once one does" >&2; exit 4; }
    LD=$(grep -vxF -f "$T/ids" "$T/ids0" | paste -sd ' ' -); fi   # the rows dropped, named in the amendment
  # GM-3 U4: in GitHub manual RET, the tests it holds that the spec at AT no longer holds (retired), first:
  # a ticket left with only retired tests is amended, marking them, never withdrawn by an apply
  if manual; then RET=$( { fld "$L" retired | tr , '\n'; fld "$L" rows | tr , '\n' | grep -v '^-*$' | while IFS= read -r _r; do awk -F'\t' -v r="$_r" '$1 == r { f = 1 } END { exit !f }' "$T/rows" || echo "$_r"; done; } | grep -v '^-*$' | awk '!s[$0]++' | paste -sd ' ' -); fi
  [ -s "$T/ids" ] || { manual && [ -n "$RET" ]; } || {   # GM-3 U4 (GM M5): a ticket of retired tests stays
    echo "ViD writer: refused — #$1 would hold no row: withdraw it (sh checks/github.sh tw-close $1)" >&2; exit 3; }
  unruled | awk -F'\t' -v I="$T/ids" 'BEGIN { while ((getline l < I) > 0) W[l] = 1 } ($2 in W)' > "$T/ur"
  REACH=$( { fld "$L" reached | tr , '\n'; cut -f2 "$T/ur"; } | grep -v '^-*$' | awk '!s[$0]++' | paste -sd ' ' -); RUL=$( { fld "$L" rulings | tr , '\n'; cut -f1 "$T/ur"; } | grep -v '^-*$' | paste -sd ' ' -)
  WHY=''; [ -z "$FIXL" ] || WHY=$(awk -F'\t' -v k="$FIXL" '$1 == "fix" && $2 == k { print $4 }' "$T/st")
  AMW=$(chgs "$1" "$S" | awk -F'\t' '{ printf "%s%s, what %s", (c++ ? "; " : ""), $1, $2 }')
  awk '/^## / { on = ($0 == "## Laws"); next } on' ".vid/tw/out/issue-$1.md" > "$T/ol" 2>/dev/null || :; { echo; laws; echo; } | awk "$A1"' /^>/ { $0 = profx(unptr($0)) } { print }' > "$T/nl"   # the laws alone, as written (OW-3: blanked as written)
  # GM-2 T5: in GitHub manual the cause is the move's own, never read from the plan= hash a taken-over ticket brings
  # GM-3 U4 (GM M5): RET, the tests it holds that the spec at AT no longer holds (retired): each stays listed in it, marked retired,
  # and leaves its rows (its log line's retired=, kept over every later writing); none is ever dropped for it, nor the ticket withdrawn
  if manual; then AMW=${AMC:-the owner\'s amendment}
    if [ -n "$RET" ]; then printf '%s\n' $RET > "$T/ret"; grep -vxF -f "$T/ret" "$T/ids" > "$T/ids.r" || :; cat "$T/ids.r" > "$T/ids"; fi
    [ -n "${NOTELL:-}" ] || mtells "$1" "$L"; return 0; fi
  if [ -n "$AMW" ]; then AMW="by plan change $AMW"; elif [ -n "$LD" ]; then AMW="as its rows $LD were ruled known limits or taken out of the plan"; elif [ "$(fld "$L" export)" = "$EXP" ] && [ -s "$T/ol" ] && ! cmp -s "$T/ol" "$T/nl"; then AMW="at the spec export $EXP, the laws it quotes changed"
  else AMW="at the spec export $EXP, the text it quotes changed"; fi; [ -z "${AMC:-}" ] || AMW=$AMC; tells "$1" "$L"; }   # GM-4 K1: a cause given is the cause
# GM-2 T5, T6: mtells <n> <its log line>, GitHub manual's `tell` lines into $T/tell: each test added, restated or taken out since its
# last writing. The hash a row was sent at is the log's; a ticket taken over with none has them rebuilt (next.sh differ against the
# applied commit: a quote that matches reads as sent at the applied line's hash, one that differs as restated). A test taken out is
# named as taken out at the owner's word, and where it went: a step (its open ticket), the to-place list, or out of the plan
mtells() { : > "$T/tell"; fld "$2" rows | tr , '\n' | grep -v '^-*$' > "$T/p0" || true
  awk -v n="$1" '$1 == "sent" && $3 == "ticket=" n { h = $4; sub(/^hash=/, "", h); H[$2] = h } END { for (r in H) print r " " H[r] }' "$T/lg" > "$T/sh"
  if [ ! -s "$T/sh" ]; then sh "$HERE/next.sh" differ "$1" "$AT" > "$T/dif" 2> "$T/dife" || ref "the rows #$1 quotes could not be read against the spec (next.sh differ): $(tail -n 1 "$T/dife")"   # P9-3
    while IFS= read -r r; do awk -F'\t' -v r="$r" '$3 == r { f = 1 } END { exit !f }' "$T/dif" || echo "$r $(rhash "$r")"; done < "$T/p0" > "$T/sh"; fi
  pm() { awk -F'\t' -v r="$1" '$1 == r { print $8; exit }' "$T/rows"; }
  went() { _s=$(stepof "$1"); if [ -n "$_s" ]; then _m=''; for _x in $(opn); do [ "$_x" != "$2" ] && [ "$(fld "$(tk "$_x")" step)" = "$_s" ] && _m=$_x; done
      if [ -n "$_m" ]; then echo "step $_s, ticket #$_m"; else echo "step $_s, not yet published"; fi
    elif awk -F'\t' -v r="$1" '$1 == r { f = 1 } END { exit !f }' .vid/tw/to-place 2>/dev/null; then echo 'the to-place list'; else echo 'out of the plan'; fi; }
  { grep -vxF -f "$T/p0" "$T/ids" | while IFS= read -r r; do printf -- '- added: %s (%s)\n' "$r" "$(pm "$r")"; done
    grep -xF -f "$T/p0" "$T/ids" | while IFS= read -r r; do h=$(awk -v r="$r" '$1 == r { print $2 }' "$T/sh"); [ "$h" = "$(rhash "$r")" ] || printf -- '- restated: %s (%s)\n' "$r" "$(pm "$r")"; done
    # GM-3 U4: a retired test is named retired, never taken out; a test whose requirement changed since the ticket's own commit, reached
    printf '%s\n' ${RET:-} > "$T/ret0"; _oc=$(ownc "$(fld "$2" at)"); : > "$T/rch"
    if [ -n "$_oc" ] && [ "$_oc" != "$AT" ] && git cat-file -e "$_oc^{commit}" 2>/dev/null; then mimp "$_oc"; awk -F'\t' '$1 == "reached" { print $2 }' "$T/mi.$_oc" > "$T/rch"; fi
    grep -xF -f "$T/ids" "$T/p0" | grep -xF -f "$T/rch" | while IFS= read -r r; do printf -- '- reached: %s (%s), a requirement it checks changed\n' "$r" "$(pm "$r")"; done
    grep -xF -f "$T/p0" "$T/ret0" | while IFS= read -r r; do printf -- '- retired: %s, the spec no longer holds it; it stays listed in this ticket, marked retired, and nothing is built for it\n' "$r"; done
    grep -vxF -f "$T/ids" "$T/p0" | grep -vxF -f "$T/ret0" | while IFS= read -r r; do printf -- '- taken out: %s (%s), at the owner'"'"'s word; it went to %s\n' "$r" "$(pm "$r")" "$(went "$r" "$1")"; done; } > "$T/tell" || true; }
# 0.26.10.29.2 (R11): tells <n> <its log line>, the amendment's comment lines into $T/tell, which ticket writes into the meta as `tell` lines
# and github.sh tw-post posts: its cause (each plan change, its what and why; else the rows ruled known limits, a landing, a ruling, or
# the export), then each row added, removed or changed since its last writing, by id and promise, one a line
tells() { : > "$T/tell"; fld "$2" rows | tr , '\n' | grep -v '^-*$' > "$T/p0" || true; chgs "$1" "$S" > "$T/cg"
  while IFS='	' read -r d w; do y=$(grep "^plan-change .* decision=$d " .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/.* why="\(.*\)" at=[^ ]*$/\1/p'); echo "Cause: plan change $d, what $w${y:+: $y}."; done < "$T/cg" > "$T/tell"   # the first lines of $T/tell
  [ -z "$LD" ] || echo "Cause: its rows $LD were ruled known limits or taken out of the plan." >> "$T/tell"
  x=$(grep -xF -f "$T/p0" "$T/st1" 2>/dev/null | paste -sd ' ' -); [ -z "$x" ] || echo "Cause: a landing changed $x, which go out in a ticket of their own." >> "$T/tell"
  x=$(for r in $REACH; do fld "$2" reached | tr , '\n' | grep -qxF "$r" || echo "$r"; done | paste -sd ' ' -); [ -z "$x" ] || echo "Cause: a ruling reached $x." >> "$T/tell"
  [ -s "$T/tell" ] || echo "Cause: the export ${EXP:-none}: the text it quotes changed." >> "$T/tell"
  pm() { awk -F'\t' -v r="$1" '$1 == r { print $8; exit }' "$T/rows"; }
  { grep -vxF -f "$T/p0" "$T/ids" | while IFS= read -r r; do printf -- '- added: %s (%s)\n' "$r" "$(pm "$r")"; done
    grep -vxF -f "$T/ids" "$T/p0" | while IFS= read -r r; do printf -- '- removed: %s (%s)\n' "$r" "$(pm "$r")"; done
    grep -xF -f "$T/p0" "$T/ids" | while IFS= read -r r; do h=$(awk -v r="$r" -v n="$1" '$1 == "sent" && $2 == r && $3 == "ticket=" n { v = $4 } END { sub(/^hash=/, "", v); print v }' "$T/lg")
      [ "$h" = "$(rhash "$r")" ] || printf -- '- changed: %s (%s)\n' "$r" "$(pm "$r")"; done; } > "$T/tr"
  if [ -s "$T/tr" ]; then { echo; cat "$T/tr"; } >> "$T/tell"; else printf '\nNo row was added, removed or changed.\n' >> "$T/tell"; fi; }
# chgs <n> <step>: each plan change recorded after the plan ticket n was last written for that changed the step's rows
# (against the plan before it), `<decision>\t<what>`
chgs() { awk -v lp="$(fld "$(tk "$1")" plan)" '$1 == "plan-change" { h = $3; sub(/^hash=/, "", h); if (on) B[++k] = p "\t" h "\t" $4 "\t" $2; if (h == lp) { on = 1; k = 0 } p = h }
    END { for (i = 1; i <= k; i++) print B[i] }' .vid/metrics-events |
    while IFS='	' read -r p h d w; do x=$(awk "$TR$SP" ".vid/plans/$p.plan" 2>/dev/null | awk -F'\t' -v s="$2" '$1 == s { print $5 }'); y=$(awk "$TR$SP" ".vid/plans/$h.plan" | awk -F'\t' -v s="$2" '$1 == s { print $5 }')
      [ "$x" = "$y" ] || printf '%s\t%s\n' "${d#decision=}" "${w#what=}"; done; }
# wd <n> <step>: `withdraw <n>`, with the newest change that changed the step's rows (decision= what=)
wd() { c=$(chgs "$1" "$2" | tail -n 1); echo "withdraw $1${c:+ decision=${c%%	*} what=${c#*	}}"; }
# prn <n> (0.26.10.28.6, R2): a pull request names ticket n, open or merged — in the round's read (github.sh round-read, kept
# by round.sh at .vid/round/read before each step and next), or in the merges ViD recorded; with no read yet, one is taken to
prn() { [ -f .vid/round/read ] || return 0; awk -F'\t' -v n="$1" '($1 == "open" || $1 == "merged") && $3 == n { f = 1 } END { exit !f }' .vid/round/read && return 0
  cat .vid/decide/merges .vid/decide/merged-tickets 2>/dev/null | awk -F'\t' -v n="$1" '(NF >= 4 && $2 == n) || (NF == 2 && $1 == n) { f = 1 } END { exit !f }'; }
# GM-3 U4, GitHub manual's one mechanism for what an apply owes. ownc <at>: the applied commit in force at that time, the newest line
# of .vid/tw/applied.log set at or before it, else its first line, else the applied commit (a ticket taken over before phase 3 too);
# never the code repository's main (base=)
ownc() { awk -F'\t' -v t="$1" 'NF >= 2 { if (f == "") f = $1; if ($2 <= t) c = $1 } END { print (c != "" ? c : f) }' .vid/tw/applied.log 2>/dev/null | grep . || applied; }
# mimp <commit>: $T/mi.<commit>, `<reset|reached>\t<row>` a line, as inventory.sh impact sorts the rows between that commit and AT;
# the design's after AT's design/, less the files deleted between the two (a deleted canvas's markers count nothing)
mimp() { [ ! -f "$T/mi.$1" ] || return 0
  [ -f "$T/atinv" ] || { git show "$AT:INVENTORY.md" > "$T/atinv" 2>/dev/null || : > "$T/atinv"; git show "$AT:PRD.md" > "$T/atprd" 2>/dev/null || : > "$T/atprd"; mkdir -p "$T/atd"; { git archive "$AT" design 2>/dev/null | tar -xf - -C "$T/atd"; } 2>/dev/null || :; }
  { git diff -z --no-renames --name-only --diff-filter=D "$1" "$AT" -- design 2>/dev/null || :; } | tr '\0' '\n' > "$T/mdel"
  sh "$HERE/inventory.sh" impact --tickets --detail --base "$1" --prd "$T/atprd" --inventory "$T/atinv" --design "$T/atd/design" --deleted "$T/mdel" > "$T/mi0" 2> "$T/mie" || die "what changed since $1 could not be read (inventory.sh impact): $(tail -n 1 "$T/mie")"
  awk -F'\t' '($1 == "reset" || $1 == "reached") && $3 != "transition" { print $1 "\t" $2 }' "$T/mi0" > "$T/mi.$1"; }
# mowed <n> <its log line>: what open ticket n is owed since its own commit (the applied commit in force at its line's at=), one line
# each: `<reset|reached> <row>` for each of its rows impact sorts so (a field it does not quote included), `retired <row>` for each
# the inventory at AT no longer holds; nothing when its own commit is AT. BL-B1 R4: the ticket is never written at the
# two commits, as quoted text alone owes nothing. Kept per ticket in $T/mw.<n>, so due and its --why read it once
mowed() { [ -f "$T/mw.$1" ] || { mowed0 "$1" "$2" > "$T/mw.$1.t" && mv "$T/mw.$1.t" "$T/mw.$1"; } || exit 2; cat "$T/mw.$1"; }
mowed0() { _oc=$(ownc "$(fld "$2" at)"); [ -n "$_oc" ] && [ "$_oc" != "$AT" ] && git cat-file -e "$_oc^{commit}" 2>/dev/null || return 0
  fld "$2" rows | tr , '\n' | grep -v '^-*$' > "$T/mr" || true; mimp "$_oc"
  awk -F'\t' -v R="$T/mr" 'BEGIN { while ((getline l < R) > 0) W[l] = 1 } ($2 in W) { print $1 " " $2 }' "$T/mi.$_oc"
  while IFS= read -r _r; do awk -F'\t' -v r="$_r" '$1 == r { f = 1 } END { exit !f }' "$T/rows" || echo "retired $_r"; done < "$T/mr"; }
# why_: due --why's GM M5 lines (GM-4 F7), after due's own: each open ticket's mowed lines, `why <n> <kind> <row>`, then
# `followup <step> <rows,>` for each started step whose newest step ticket is closed and that mfollow owes rows
why_() { manual || return 0
  mwall || :; for n in $(opn); do [ ! -f "$T/mwall" ] || [ -s "$T/mw.$n" ] || continue; mowed "$n" "$(tk "$n")" > "$T/wy"; [ ! -s "$T/wy" ] || sed "s/^/why $n /" "$T/wy"; done
  mfall || :   # the steps mfall finds nothing for left out; when it could not be made, every started step asked of mfollow
  mstarted > "$T/wst"; awk -F'\t' -v M="$T/mfa" 'BEGIN { while ((r = (getline l < M)) > 0) { split(l, a, "\t"); K[a[1]] = 1 } } $4 != "" && (r < 0 || ($1 in K)) { print $1 }' "$T/wst" | while IFS= read -r _s; do
    _f=$(mfollow "$_s" | paste -sd , -); [ -z "$_f" ] || printf 'followup %s %s\n' "$_s" "$_f"; done; }
# ---- R12-SPEED part A: GitHub manual's passes, each over every open ticket or every step at once, its rows the same as the function it
# stands before gives. A pass that could not be made whole returns 1, and that function works each one out as before, in its own words ----
# OWNAT, ownc's rule in awk: ocl() loads .vid/tw/applied.log, oc(<at>) is the applied commit in force at that time, APL (what applied
# prints) with no line there: never AT, which VID_WRITER_AT names
OWNAT='function ocl(   l, a) { while ((getline l < ".vid/tw/applied.log") > 0) if (split(l, a, "\t") >= 2) { OC[++noc] = a[1]; OD[noc] = a[2]; if (OF == "") OF = a[1] } }
  function oc(t,   i, c) { c = ""; for (i = 1; i <= noc; i++) if (OD[i] <= t) c = OC[i]; return c != "" ? c : (OF != "" ? OF : APL) }'
# mimps <file>: mimp of each commit the file names, each once, less AT and one this repository does not hold (mowed0's two tests); 1
# when one could not be read
mimps() { sort -u "$1" | while IFS= read -r _c; do [ -n "$_c" ] && [ "$_c" != "$AT" ] && [ ! -f "$T/mi.$_c" ] || continue
    git cat-file -e "$_c^{commit}" 2> /dev/null || continue; ( mimp "$_c" ) 2> /dev/null || exit 1; done; }
# mwall: $T/mw.<n>, what mowed keeps, for every open ticket
mwall() { [ ! -f "$T/mwall" ] || return 0; opn > "$T/wop"
  awk -v APL="$(applied)" "$KV$OWNAT"' BEGIN { ocl() } FILENAME == ARGV[1] { O[$1] = 1; next } ($1 == "published" || $1 == "amended") && ($2 in O) { L[$2] = $0 }
    END { for (n in L) { $0 = L[n]; print n "\t" oc(kv("at")) "\t" kv("rows") } }' "$T/wop" "$T/lg" > "$T/wol" || return 1
  cut -f2 "$T/wol" > "$T/woc"; mimps "$T/woc" || return 1
  awk -F'\t' -v AT="$AT" -v TD="$T" -v RW="$T/rows" 'BEGIN { while ((getline l < RW) > 0) { split(l, a, "\t"); RID[a[1]] = 1 } }
    { f = TD "/mw." $1; printf "" > f; if ($2 == AT || $2 == "") { close(f); next }
      if (!($2 in N)) { g = TD "/mi." $2; N[$2] = -1; while ((r = (getline l < g)) >= 0) { if (N[$2] < 0) N[$2] = 0; if (!r) break; M[$2, ++N[$2]] = l } close(g) }
      if (N[$2] < 0) { close(f); next }   # no such commit here: mowed0 owes nothing for it
      split("", W); m = split($3, a, ","); for (i = 1; i <= m; i++) if (a[i] !~ /^-*$/) W[a[i]] = 1
      for (i = 1; i <= N[$2]; i++) { split(M[$2, i], b, "\t"); if (b[2] in W) print b[1] " " b[2] > f }
      for (i = 1; i <= m; i++) if (a[i] !~ /^-*$/ && !(a[i] in RID)) print "retired " a[i] > f; close(f) }' "$T/wol" || return 1; : > "$T/mwall"; }
# mquiet: the open tickets that owe nothing for certain, one a line; due1 stays the one judge of every other, so in doubt a ticket is
# not named. Quiet (GM-2 T6, GM M5, BL-B1 R1 as due1 and amendset hold them): a step or skeleton ticket of a step the plan holds; at
# least one test, each in the rows table (none retired) and still in that step; no retired= of an earlier writing; mwall gave it nothing;
# and, for the newest open ticket of its step, no test of the step that no ticket of it held (the log read as lgof reads it), known limits,
# accepted ones and those that wait for the owner's answer apart. A ground added to due1 or to amendset is added here, and to the plants of the case call-cost-passes-court
mquiet() { mwall || return 0; while IFS= read -r _q; do [ ! -f "$T/mw.$_q" ] || [ -s "$T/mw.$_q" ] || printf '%s\n' "$_q"; done < "$T/wop" > "$T/wnil"
  awk -v OP="$T/wop" -v NL="$T/wnil" -v LG="$T/lg" -v LC="$T/lgc" -v SP="$T/steps" -v RW="$T/rows" -v STF="$T/st" -v WF="$T/wait" '
    function f_(l, k,   w, m, i) { m = split(l, w, " "); for (i = 2; i <= m; i++) if (index(w[i], k "=") == 1) return substr(w[i], length(k) + 2); return "" }
    BEGIN { while ((getline l < OP) > 0) { O[l] = 1; K[++n] = l } while ((getline l < NL) > 0) NIL[l] = 1; while ((getline l < WF) > 0) LM[l] = 1
      while ((getline l < RW) > 0) { split(l, a, "\t"); RID[a[1]] = 1; if (a[2] == "row" && a[6] ~ /^(limit|later|record)$/) LM[a[1]] = 1 }
      while ((getline l < STF) > 0) { split(l, a, "\t"); if (a[1] == "rs") ST[a[2]] = a[3] }
      while ((getline l < SP) > 0) { split(l, a, "\t"); SR[a[1]] = SR[a[1]] " " a[5]; m = split(a[5], r, " "); for (j = 1; j <= m; j++) IN[a[1], r[j]] = 1 }
      while ((getline l < LG) > 0) { split(l, a, " "); if ((a[1] == "published" || a[1] == "amended") && (a[2] in O)) L[a[2]] = l }
      while ((getline l < LC) > 0) { split(l, a, " "); if (a[1] == "published" || a[1] == "amended") { s = f_(l, "step"); m = split(f_(l, "rows"), r, ","); for (j = 1; j <= m; j++) HE[s, r[j]] = 1 } }
      for (i = 1; i <= n; i++) { t = K[i]; if (f_(L[t], "kind") !~ /^(step|skeleton)$/) continue; s = f_(L[t], "step"); if (!(s in NW) || t + 0 > NW[s] + 0) NW[s] = t }
      for (i = 1; i <= n; i++) { t = K[i]; l = L[t]; s = f_(l, "step"); if (!(t in NIL) || f_(l, "kind") !~ /^(step|skeleton)$/ || !(s in SR) || f_(l, "retired") !~ /^[-,]*$/) continue
        ok = 0; m = split(f_(l, "rows"), r, ","); for (j = 1; j <= m; j++) { if (r[j] ~ /^-*$/) continue; ok = 1; if (!(r[j] in RID) || !((s, r[j]) in IN)) { ok = 0; break } }
        if (ok && NW[s] == t) { m = split(SR[s], r, " "); for (j = 1; j <= m; j++) { x = r[j]; if (!((s, x) in HE) && !(x in LM) && ST[x] !~ /^(known-limit|accepted|accepted-by-ruling)$/) { ok = 0; break } } }
        if (ok) print t } }'; }
# mfall: $T/mfa, `<step> TAB <row>`, mfollow's rows for every step of the plan, in the plan's order
mfall() { [ ! -f "$T/mfa" ] || return 0; opn > "$T/fo"
  awk -v AT="$AT" -v APL="$(applied)" -v FO="$T/fo" -v SP="$T/steps" "$KV$OWNAT"' BEGIN { ocl(); while ((getline l < FO) > 0) O[l] = 1 }
    $1 == "withdrawn" { W[$2] = 1 } $1 == "published" || $1 == "amended" { m = split(kv("rows"), a, ","); for (j = 1; j <= m; j++) { N[a[j]] = $2; A[a[j]] = kv("at") } }
    END { while ((getline l < SP) > 0) { split(l, a, "\t"); m = split(a[5], r, " "); for (j = 1; j <= m; j++) { x = r[j]; if (!(x in N) || (N[x] in W) || (N[x] in O)) continue; c = oc(A[x]); if (c != "" && c != AT) print a[1] "\t" x "\t" c } } }' "$T/lg" > "$T/fa" || return 1
  cut -f3 "$T/fa" | sort -u > "$T/fac"; while IFS= read -r _c; do ( mimp "$_c" ) 2> /dev/null || return 1; done < "$T/fac"
  awk -F'\t' -v TD="$T" -v RW="$T/rows" -v STF="$T/st" 'BEGIN { while ((getline l < RW) > 0) { split(l, a, "\t"); if (a[2] == "row" && a[6] ~ /^(limit|later|record)$/) LM[a[1]] = 1 } while ((getline l < STF) > 0) { split(l, a, "\t"); if (a[1] == "rs") ST[a[2]] = a[3] } }
    !($3 in S) { S[$3] = 1; g = TD "/mi." $3; while ((r = (getline l < g)) > 0) { split(l, a, "\t"); M[$3, a[2]] = 1 } if (r < 0) exit 1; close(g) }
    (($3, $2) in M) && !($2 in LM) && ST[$2] != "known-limit" { print $1 "\t" $2 }' "$T/fa" > "$T/mfa.t" || return 1
  mnew; [ ! -s "$T/mnw" ] || { awk -F'\t' 'FILENAME != ARGV[3] { W[$1, $2] = 1; next } { m = split($5, r, " "); for (j = 1; j <= m; j++) if (($1, r[j]) in W) print $1 "\t" r[j] }' "$T/mfa.t" "$T/mnw" "$T/steps" > "$T/mfb"; cat "$T/mfb" > "$T/mfa.t"; }
  mv "$T/mfa.t" "$T/mfa"; }
# mnew: $T/mnw, `<step> TAB <row>`, the rows a follow-up takes though no ticket of their step ever held them (the log read as lgof reads it; a fix or reached ticket counts for any step): of a step that had a
# step or skeleton ticket, not withdrawn, and has none open (while one is, its next amendment takes them, amendset); one a plan change added, or moved in from another step (SP-F85), or that waited
# for the owner and is answered. A deploy-owed one too: its gate asks it of the team by its ticket alone.
# Never one that waits still, a known limit, a later-phase row, a record or one the handed record holds settled
mnew() { [ ! -f "$T/mnw" ] || return 0; opn > "$T/mno"
  awk -v OP="$T/mno" -v LC="$T/lgc" -v SP="$T/steps" -v RW="$T/rows" -v STF="$T/st" -v WF="$T/wait" '
    function f_(l, k,   w, m, i) { m = split(l, w, " "); for (i = 2; i <= m; i++) if (index(w[i], k "=") == 1) return substr(w[i], length(k) + 2); return "" }
    BEGIN { while ((getline l < OP) > 0) O[l] = 1; while ((getline l < WF) > 0) X[l] = 1
      while ((getline l < RW) > 0) { split(l, a, "\t"); if (a[2] == "row") R[a[1]] = 1; if (a[6] ~ /^(limit|later|record)$/) X[a[1]] = 1 }
      while ((getline l < STF) > 0) { split(l, a, "\t"); if (a[1] == "rs") H[a[2]] = a[3] }
      while ((getline l < LC) > 0) { split(l, a, " "); if (a[1] == "withdrawn") delete P[a[2]]; if (a[1] != "published" && a[1] != "amended") continue
        if (a[1] == "published") { if (f_(l, "kind") ~ /^(step|skeleton)$/) P[a[2]] = f_(l, "step"); else F[a[2]] = 1 }
        s = f_(l, "step"); m = split(f_(l, "rows"), r, ","); for (j = 1; j <= m; j++) if (a[2] in F) X[r[j]] = 1; else HE[s, r[j]] = 1 }
      for (n in P) if (n in O) OS[P[n]] = 1; else S[P[n]] = 1
      while ((getline l < SP) > 0) { split(l, a, "\t"); if (!(a[1] in S) || (a[1] in OS)) continue; m = split(a[5], r, " ")
        for (j = 1; j <= m; j++) { x = r[j]; if ((x in R) && !(x in X) && !((a[1], x) in HE) && H[x] !~ /^(accepted|accepted-by-ruling|known-limit|owed|paid)$/) print a[1] "\t" x } } }' < /dev/null > "$T/mnw"; }
# mstarted: each step of the plan that started (started's rule), in the plan's order, with its kind, whether a step or skeleton ticket of it
# was published (owed_'s test, the log read as lgof reads it) and its newest one not withdrawn (fup): `<step> TAB <kind> TAB <1|0> TAB <n>`
mstarted() { { cat .vid/metrics-events 2> /dev/null || :; } | awk -v SP="$T/steps" -v LG="$T/lg" -v LC="$T/lgc" '
    function f_(l, k,   w, m, i) { m = split(l, w, " "); for (i = 2; i <= m; i++) if (index(w[i], k "=") == 1) return substr(w[i], length(k) + 2); return "" }
    /^step-start / { l = $0; while (match(l, / step=[^ ]+ /)) { S[substr(l, RSTART + 6, RLENGTH - 7)] = 1; l = substr(l, RSTART + RLENGTH - 1) } }
    END { while ((getline l < LG) > 0) if (l ~ /^(published|amended) /) S[f_(l, "step")] = 1
      while ((getline l < LC) > 0) { split(l, a, " "); if (a[1] == "published" && f_(l, "kind") ~ /^(step|skeleton)$/) { s = f_(l, "step"); H[s] = 1; P[a[2]] = s } else if (a[1] == "withdrawn") delete P[a[2]] }
      for (n in P) if (!(P[n] in F) || n + 0 > F[P[n]] + 0) F[P[n]] = n
      while ((getline l < SP) > 0) { split(l, a, "\t"); if (a[1] in S) print a[1] "\t" a[6] "\t" ((a[1] in H) ? 1 : 0) "\t" ((a[1] in F) ? F[a[1]] : "") } }'; }
# mfollow <step>: GitHub manual's follow-up of a step (GM-3 U4): exactly the rows of the step whose newest writing is a ticket no longer
# open (nor withdrawn) and that impact sorts reset or reached between that writing's own commit and AT, and those no ticket of the step ever held
# (mnew), never the step's others; known limits apart
mfollow() { if [ -f "$T/mfa" ]; then awk -F'\t' -v s="$1" '$1 == s { print $2 }' "$T/mfa"; return 0; fi   # made by owed_ or why_ (mfall)
  srows "$1" > "$T/mff"; mnew; opn > "$T/fo"
  awk "$KV"' $1 == "withdrawn" { W[$2] = 1 } $1 == "published" || $1 == "amended" { m = split(kv("rows"), a, ","); for (j = 1; j <= m; j++) { N[a[j]] = $2; A[a[j]] = kv("at") } }
    END { for (r in N) if (!(N[r] in W)) print r "\t" N[r] "\t" A[r] }' "$T/lg" > "$T/fh"
  while IFS= read -r _r; do ! grep -qxF "$1	$_r" "$T/mnw" || { echo "$_r"; continue; }; _l=$(awk -F'\t' -v r="$_r" '$1 == r { print $2 "\t" $3 }' "$T/fh"); [ -n "$_l" ] || continue
    ! grep -qx "${_l%%	*}" "$T/fo" || continue; _oc=$(ownc "${_l#*	}"); [ -n "$_oc" ] && [ "$_oc" != "$AT" ] || continue; mimp "$_oc"
    awk -F'\t' -v r="$_r" '$2 == r { f = 1 } END { exit !f }' "$T/mi.$_oc" && ! lim "$_r" && echo "$_r"; done < "$T/mff"; return 0; }
# FP-P3 R3: rowchg <n> <its log line>, after due's rewrite of open ticket n into $T/re.md: true when it would hold other rows, one of its
# rows' inventory line differs from the hash its newest `sent` line for this ticket recorded, the rows a ruling reached or the rulings
# differ from its log line's reached= and rulings=, or a decision RM named for its step (.vid/tw/named, $T/named as reqs read it) is
# in full in the rewrite and not in the writing posted (.vid/tw/out/issue-<n>.md); tkq <n>, ticket n's newest published, amended or
# noted line, whose qhash= a note is owed against; fset <line> <key>, the key's comma list as a sorted set (its order is no change)
fset() { fld "$1" "$2" | tr , '\n' | sort -u | paste -sd , -; }
rowchg() { _m=$(sed -n 1p "$T/re.meta"); [ "$(fset "$_m" rows)" = "$(fset "$2" rows)" ] && [ "$(fset "$_m" reached)" = "$(fset "$2" reached)" ] && [ "$(fset "$_m" rulings)" = "$(fset "$2" rulings)" ] || return 0
  awk -v n="$1" '$1 == "sent" && $3 == "ticket=" n { h = $4; sub(/^hash=/, "", h); H[$2] = h } END { for (r in H) print r " " H[r] }' "$T/lg" > "$T/rsh"
  for _r in $(cat "$T/ids"); do [ "$(awk -v r="$_r" '$1 == r { print $2 }' "$T/rsh")" = "$(rhash "$_r")" ] || return 0; done
  for _d in $(cat "$T/named" 2>/dev/null); do grep -qF "> - **$_d**" "$T/re.md" && ! grep -qF "> - **$_d**" ".vid/tw/out/issue-$1.md" 2>/dev/null && return 0; done; return 1; }
tkq() { awk -v n="$1" '($1 == "published" || $1 == "amended" || $1 == "noted") && $2 == n { l = $0 } END { print l }' "$T/lg"; }
# bw <n>: ticket n's newest writing the team has, the base of what is owed and of a note (note_)
bw() { if [ "$(tkq "$1" | cut -d' ' -f1)" = noted ]; then echo "$OUT/noted-$1.md"; else echo "$OUT/issue-$1.md"; fi; }
# due: what the round owes (R7, R9); R2 (0.26.10.28.6): a fix ticket whose every row is a known limit, with no pull request
# naming it, `withdraw <n> limits=<rows>`; with one, nothing, so it merges
# BL-B1 R6 (F-54): with DUEL set (handovers or fresh limited to named tickets), due computes the open tickets of $T/duen alone and
# none of its new lines; duen prints the open tickets it computes
duen() { if [ -n "${DUEL:-}" ]; then opn | grep -xF -f "$T/duen" || :; else opn; fi; }
# dueset <n>…: $T/duen, the open tickets an amendment of those named computes: each named one open, and each open ticket holding a
# row one of them gains (whose handover is logged before they are written); DUEL set. For the named tickets the lines equal due's
dueset() { EXP=$(awk '$1 == "export" { v = $2 } END { print v }' "$T/lg"); opn > "$T/dso"; : > "$T/duen"; : > "$T/gain"
  for _n; do grep -qx "$_n" "$T/dso" || continue; echo "$_n" >> "$T/duen"; ( NOTELL=1; amendset "$_n" ) > /dev/null 2>&1 || continue
    fld "$(tk "$_n")" rows | tr , '\n' > "$T/dsr"; grep -vxF -f "$T/dsr" "$T/ids" >> "$T/gain" || :; done
  if [ -s "$T/gain" ]; then for _m in $(cat "$T/dso"); do grep -qx "$_m" "$T/duen" && continue; ! fld "$(tk "$_m")" rows | tr , '\n' | grep -qxF -f "$T/gain" || echo "$_m" >> "$T/duen"; done; fi; DUEL=1; }
# due1 <n>: open ticket n's lines of due, and in $T/ho1 the handovers its amendment makes. When its amendment could not be worked out
# (an exit but 0, 3 or 4) it leaves $T/keep-not, so the call keeps nothing of due (lib.sh dpart); its lines are as they were
due1() { n=$1; L=$(tk "$n"); k=$(fld "$L" kind); s=$(fld "$L" step)
  # GM-3 U4: in GitHub manual a ticket whose tests are all retired stays, amended: never withdrawn for it
  _ar=''; if manual; then _ar=1; for _r in $(fld "$L" rows | tr , ' '); do [ "$_r" = - ] && continue; ! awk -F'\t' -v r="$_r" '$1 == r { f = 1 } END { exit !f }' "$T/rows" || _ar=''; done
    [ -n "$(fld "$L" rows | tr -d ',-')$(fld "$L" retired)" ] || _ar=''; fi
  # once its amendment marks them (no live test left in its rows=), its withdrawal is owed, the owner's move
  # (GM-2 T6); an apply never posts it
  if [ -n "$_ar" ] && [ -z "$(fld "$L" rows | tr -d ',-')" ]; then echo "withdraw $n retired=$(fld "$L" retired)"; return 0; fi
  if [ -z "$_ar" ] && { [ "$k" = step ] || [ "$k" = skeleton ]; } && ! awk -F'\t' -v s="$s" '$1 == s { f = 1 } END { exit !f }' "$T/steps"; then wd "$n" "$s"; return 0; fi
  HB=$(bw "$n"); rc=0; if manual; then ( NOTELL=1; amendset "$n" ) > /dev/null 2>&1 || rc=$?; else   # GM-2 T6: what is owed is the rows alone
    ( amendset "$n"; ticket "$T/re.md" ) > /dev/null 2>&1 || rc=$?; fi
  # 0.26.10.29.2 (R11): with a pull request naming it, the known-limit fix ticket is told once (`tell <n> limits=`, github.sh tw-tell), not withdrawn
  if [ "$rc" = 4 ]; then x=$(paste -sd , "$T/ids0"); if prn "$n"; then grep -qx "told $n limits=$x at=.*" "$T/lg" || echo "tell $n limits=$x"; else echo "withdraw $n limits=$x"; fi
  elif [ "$rc" = 3 ]; then wd "$n" "$s"
  # GM-2 T5, T6: in GitHub manual an amendment is owed only when the plan's rows differ from the log line's; never a withdrawal for size
  # GM-3 U4: and when, since its own commit, mowed names a row reset, reached or retired (BL-B1 R4: never for quoted text alone)
  elif manual; then if [ "$rc" = 0 ] && { [ "$(sort -u "$T/ids")" != "$(fld "$L" rows | tr , '\n' | grep -v '^-*$' | sort -u)" ] || [ -n "$(mowed "$n" "$L")" ]; }; then
      if fld "$L" rows | tr , '\n' | grep -v '^-*$' | grep -qvxF -f "$T/ids"; then echo "2 amend $n"; printf '%s\ta\t%s\n' "$n" "$(fld "$L" rows | tr , '\n' | grep -v '^-*$' | grep -vxF -f "$T/ids" | paste -sd , -)" >> "$T/ho1"; else echo "3 amend $n"; fi; fi
  # 0.26.10.29.2 (R11): a step or skeleton ticket that lost more than half of the rows it held at its last writing is withdrawn, not
  # amended, its step kept (`kept=`): its kept rows go out in a new ticket that names it (R3's `- earlier work:`)
  elif [ "$rc" = 0 ] && { [ "$k" = step ] || [ "$k" = skeleton ]; } && [ "$(fld "$L" rows | tr , '\n' | grep -v '^-*$' | grep -cvxF -f "$T/ids")" -gt "$(($(fld "$L" rows | tr , '\n' | grep -c .) / 2))" ]; then echo "$(wd "$n" "$s") kept=$s"
  # FP-P3 R3: in GitHub auto an amendment is owed only on a row change (rowchg); any other change to what it quotes owes `note <n>`
  elif [ "$rc" != 0 ] || rowchg "$n" "$L"; then if [ "$rc" = 0 ] && fld "$L" rows | tr , '\n' | grep -v '^-*$' | grep -qvxF -f "$T/ids"; then echo "2 amend $n"; printf '%s\ta\t%s\n' "$n" "$(fld "$L" rows | tr , '\n' | grep -v '^-*$' | grep -vxF -f "$T/ids" | paste -sd , -)" >> "$T/ho1"; else echo "3 amend $n"; fi
  elif [ "$(fld "$(sed -n 1p "$T/re.meta")" qhash)" != "$(fld "$(tkq "$n")" qhash)" ]; then echo "3 note $n"; fi
  case ${rc:-0} in 0|3|4) ;; *) : > "$T/keep-not" ;; esac; }
# owed_: the steps owed a ticket, due's step loop
owed_() {
  # GM-3 U4: in GitHub manual per row, the skeleton's step too, beside an open ticket: every step in one pass (mstarted, mfall)
  if manual && mfall; then mstarted | awk -F'\t' -v M="$T/mfa" 'BEGIN { while ((getline l < M) > 0) { split(l, a, "\t"); K[a[1]] = 1 } }
      $3 == 0 { print ($2 == "skeleton") ? "new skeleton" : "new step " $1; next } ($1 in K) { print "new step " $1 }' | while read -r _w k s; do
      ! allwait "${s:-$(awk -F'\t' '$6 == "skeleton" { print $1; exit }' "$T/steps")}" || continue; echo "new $k${s:+ $s}"; done; return 0; fi
  awk -F'\t' '{ print $1 "\t" $6 }' "$T/steps" | while IFS='	' read -r s kd; do started "$s" || continue
    if ! awk "$KV"' $1 == "published" && kv("step") == s && kv("kind") ~ /^(step|skeleton)$/ { f = 1 } END { exit !f }' s="$s" "$(lgof "$s")"; then
      ! allwait "$s" || continue   # every row of it waits for the owner's answer
      if [ "$kd" = skeleton ]; then echo 'new skeleton'; else echo "new step $s"; fi
    elif manual; then [ -z "$(mfollow "$s")" ] || echo "new step $s"   # GM-3 U4: per row, the skeleton's step too, beside an open ticket
    elif [ -n "$(lnew "$s")" ]; then sopen "$s" || echo "new step $s"   # R1 (0.26.10.28.10): never beside an open ticket of the step
    elif [ "$kd" != skeleton ] && ! for n in $(opn); do [ "$(fld "$(tk "$n")" step)" = "$s" ] && echo y; done | grep -q y; then
      if manual; then [ -z "$(mfollow "$s")" ] || echo "new step $s"; continue; fi   # GM-3 U4: exactly the closed tickets' reset or reached rows
      srows "$s" | while IFS= read -r r; do lim "$r" || [ "$(sentin "$r" "$s")" = "$(rhash "$r")" ] || { echo "new step $s"; break; }; done; fi
  done; }
due() {
  EXP=$(awk '$1 == "export" { v = $2 } END { print v }' "$T/lg"); : > "$T/due"; : > "$T/ho"
  # GM-2 T6, GM M5: in GitHub manual the open tickets that owe nothing for certain are left out first (mquiet); limited to the tickets named
  # (DUEL) none is, so nothing is read for the others
  : > "$T/quiet"; if manual && [ -z "${DUEL:-}" ]; then mquiet > "$T/quiet" || : > "$T/quiet"; fi
  for n in $(duen | grep -vxF -f "$T/quiet" || :); do : > "$T/ho1"; ( due1 "$n" ); cat "$T/ho1" >> "$T/ho"; done > "$T/dt"   # 0.26.10.29.2 (R3): withdrawals, then the amendments of tickets losing rows, then the rest, so each loser's handover is logged before any ticket receiving its rows is written
  { grep -v '^[23] ' "$T/dt"; sed -n 's/^2 //p' "$T/dt"; sed -n 's/^3 //p' "$T/dt"; } || true
  # 0.26.10.29.2 (R3): $T/ho, the handovers these lines will make, `<n> TAB w|a TAB <rows>` (a withdrawal's every row, an
  # amendment's lost rows), for `handovers`: github.sh tw-handovers logs them before any ticket is written, so their order never matters
  { grep '^withdraw ' "$T/dt" || true; } | grep -v ' limits=\| retired=' | while read -r _w n _x; do printf '%s\tw\t%s\n' "$n" "$(fld "$(tk "$n")" rows)" >> "$T/ho"; done
  [ -z "${DUEL:-}" ] || return 0   # BL-B1 R6: limited, the named tickets' lines alone
  ( owed_ ) > "$T/due"
  listed fix > "$T/lf"; awk -F'\t' -v LF="$T/lf" 'BEGIN { while ((getline l < LF) > 0) D[l] = 1 } $1 == "fix" && !($2 in D) && !s[$2]++ { print $2 "\t" $3 }' "$T/st" | while IFS='	' read -r k rs; do
    for r in $(printf '%s' "$rs" | tr , ' '); do lim "$r" || { echo "new fix $k"; break; }; done; done >> "$T/due"
  cat "$T/due"; grep -q '^new ' "$T/due" || { pendreach; [ -z "$REACH" ]; } || echo 'new reached'; }
# FP-P3 R3: note_ <n>, open ticket n written again as an amendment would write it, then compared with its newest writing posted or
# noted (.vid/tw/out/issue-<n>.md, or noted-<n>.md when a note is newest): the note into .vid/tw/out/note-<n>.md, the new writing
# beside it (note-<n>.writing, kept as noted-<n>.md once posted) and its meta (`kind=note ticket= qhash= plan= export=`, then its inputs line). Its lines
# name each decision added, changed or no longer carried (a decision changed only from in full to an index line, or back, is not
# changed), then the other quoted sections whose text differs; its quoted words pass the writer's rewriting and its check. The meta's
# named= counts them
note_() { N=$1; case $N in ''|*[!0-9]*) die 'usage — sh checks/writer.sh write note <n>' ;; esac
  amendset "$N"; [ "$K" = skeleton ] || [ -n "$(sv eng)" ] || noeng; ticket "$T/nw.md"; BW=$(bw "$N"); [ -f "$BW" ] || ref "no writing of #$N is kept ($BW)"
  dl() { awk '/^## / { on = ($0 == "## Decisions"); next } on && match($0, /^> - \*\*D-[0-9]+\*\*[ \t]*/) { id = substr($0, 7, RLENGTH - 6); sub(/\*\*[ \t]*$/, "", id); print id "\tF\t" substr($0, RLENGTH + 1); next }
      on && match($0, /^> - D-[0-9]+: /) { id = substr($0, 5, RLENGTH - 6); print id "\tI\t" substr($0, RLENGTH + 1) }' "$1"; }
  dl "$BW" > "$T/d0"; dl "$T/nw.md" > "$T/d1"
  awk -F'\t' -v D0="$T/d0" "$CUT"' function fw(f, t) { return f == "F" ? cut(t) : t }
    BEGIN { while ((getline l < D0) > 0) { split(l, a, "\t"); F0[a[1]] = a[2]; X0[a[1]] = a[3]; O[++n] = a[1] } }
    { S[$1] = 1; if (!($1 in F0)) print "- added: " $1 ": " fw($2, $3); else if (F0[$1] == $2 ? X0[$1] != $3 : fw(F0[$1], X0[$1]) != fw($2, $3)) print "- changed: " $1 ": " fw($2, $3) }
    END { for (i = 1; i <= n; i++) if (!(O[i] in S)) print "- no longer carried: " O[i] }' "$T/d1" > "$T/nd"
  qs() { awk -v s="$2" '/^## / { c = substr($0, 4); next } s == "Header" ? (c == "Header" && /^- (kind|step|rows|earlier work):/) : (c == s)' "$1"; }
  _o=''; _c=0; for _s in Header 'The step' Rows Requirements 'Rules that bear on these rows' Laws Non-goals 'Rows a ruling reached' 'Grading checklist and records' 'Golden sets' 'The stack and hosting'; do
    qs "$BW" "$_s" > "$T/s0"; qs "$T/nw.md" "$_s" > "$T/s1"; cmp -s "$T/s0" "$T/s1" || { _o="$_o${_o:+, }$( [ "$_s" = Header ] && echo 'the header' || echo "$_s")"; _c=$((_c + 1)); }; done
  # `## Read this first`: each item added or no longer there, quoted whole under its part's name (a decision named above is not said twice)
  rtu() { rtf "$1" | awk -v ND="$T/nd" 'BEGIN { while ((getline l < ND) > 0) if (match(l, /D-[0-9]+/)) D[substr(l, RSTART, RLENGTH)] = 1 } function out() { if (u != "") print p "\t" u; u = "" }
      /^\*[A-Z].*\*$/ { out(); p = substr($0, 2, length($0) - 2); next } /^[ \t]*$/ { next } /^- / { out(); u = substr($0, 3); next }
      /^> - / { out(); if (match($0, /^> - \*\*D-[0-9]+/) && (substr($0, 7, RLENGTH - 6) in D)) next; u = substr($0, 5); next } { gsub(/\t/, " "); u = u "\t" $0 } END { out() }'; }
  rtu "$BW" > "$T/r0"; rtu "$T/nw.md" > "$T/r1"
  { grep -vxF -f "$T/r0" "$T/r1" | sed 's/^\([^	]*\)	/- \1, added: /'; grep -vxF -f "$T/r1" "$T/r0" | sed 's/^\([^	]*\)	\([^	]*\).*/- \1, no longer there: \2/'; } | tr '\t' '\n' > "$T/rd" || :
  [ ! -s "$T/rd" ] || _c=$((_c + 1))
  faultnews "$BW" "$T/nw.md" > "$T/fn"; [ ! -s "$T/fn" ] || _c=$((_c + 1))
  { printf 'vid: note. At the spec export %s, what this ticket quotes beside its rows changed. No row of it changed: earlier results stand.\n' "$EXP"
    [ ! -s "$T/nd" ] || { echo; awk "$A1"' { print profx(unq(unptr($0))) }' "$T/nd"; }
    [ -z "$_o" ] || printf '\nAlso changed: %s.\n' "$_o"
    [ ! -s "$T/rd" ] || { printf '\nRead this first, at the top of the ticket, changed:\n\n'; cat "$T/rd"; }
    [ ! -s "$T/fn" ] || { printf '\nFaulted rows, as they now stand:\n\n'; cat "$T/fn"; fcsay "$T/fn"; }
    { [ -s "$T/rd" ] && [ ! -s "$T/nd" ] && [ -z "$_o" ]; } || printf '\nEach %sis in full in the spec repository at that export.\n' "$([ ! -s "$T/rd" ] || echo 'of the others ')"; } > "$T/nt" || exit 1
  awk "$A1"' (x = ptr($0)) != "" { print "line " NR ": a pointer into ViD" "\047" "s records — " x } (x = prof($0)) != "" { print "line " NR ": profanity — " x }
    unq($0) != $0 { print "line " NR ": an owner quote — " substr($0, 1, 40) }' "$T/nt" > "$T/ref"
  [ ! -s "$T/ref" ] || { sed 's/^/ViD writer: check refused — /' "$T/ref" >&2; exit 1; }
  F=$OUT/note-$N.md; put "$F" < "$T/nt" || exit 1; put "$OUT/note-$N.writing" < "$T/nw.md" || exit 1
  # named=: how many decisions and sections the note names; 0 (a writing changed only in form, the upgrade's in-full to index lines) is posted by no one (github.sh tw-act note)
  { printf 'kind=note ticket=%s qhash=%s plan=%s export=%s named=%s\n' "$N" "$(qhash "$T/nw.md")" "$PH" "$EXP" "$(($(wc -l < "$T/nd") + _c))"; inputs; } | put "${F%.md}.meta" || exit 1; echo "$F"; }
# inputs: a meta's `inputs at=<the commit its quotes were read at> hand=<cksum of .vid/tw/handed>` line, a line of its own after the
# first, which is the log line's fields (whose at= is the time it was posted); fresh compares both
hsum() { cksum < "$HF" | cut -d' ' -f1; }
inputs() { printf 'inputs at=%s hand=%s\n' "$AT" "$(hsum)"; }
# fresh <file> [<n>] (fix 2): one line per thing that moved since the file was written — the plan's recorded hash, the
# newest export, the commit its quotes are read at, the handed records, and its ticket work (new, or the amendment of #n), which due must owe now — so no stale file is posted
fresh() {
  M=$(sed -n 1p "${1%.md}.meta"); NB=$(sed -n 's/^- number: //p' "$1" | head -n 1); EXP=$(awk '$1 == "export" { v = $2 } END { print v }' "$T/lg")
  [ "$(fld "$M" plan)" = "$PH" ] || echo "the plan moved: $1 was written for the plan $(fld "$M" plan); the recorded plan is now $PH"
  [ "$(fld "$M" export)" = "$EXP" ] || echo "the export moved: $1 was written at the export $(fld "$M" export); the newest is ${EXP:-none}"
  # the commit its quotes were read at, and the handed records (a meta with no inputs line, written before them, is stale once)
  I=$(sed -n 's/^inputs //p' "${1%.md}.meta" | head -n 1)
  [ "$(fld "$I" at)" = "$AT" ] || echo "the spec moved: $1 was written at the commit $(fld "$I" at | grep . || echo '(not recorded)'); the spec is now read at $AT"
  [ "$(fld "$I" hand)" = "$(hsum)" ] || echo "the handed records moved: .vid/tw/handed changed since $1 was written"
  if [ "$(fld "$M" kind)" = task ]; then tparse "$(fld "$M" key)"; [ "$(fld "$M" hash)" = "$THS" ] || echo "the task moved: $1 was written from another $TF"   # the DevAgent communication design §4.3: due owes a task nothing
    if [ "$NB" != pending ]; then [ "$2" = "$NB" ] && [ -n "$(opnt | grep -x "$NB")" ] || echo "the ticket work moved: $1 was written as the amendment of open task #$NB, not posted as one"
    elif [ -n "$2" ]; then echo "the ticket work moved: $1 was written as a new ticket, not the amendment of #$2"; elif [ -n "$(tkey "$(fld "$M" key)")" ]; then echo "the ticket work moved: $(fld "$M" key) is published already, #$(tkey "$(fld "$M" key)")"; fi; return 0; fi
  case $(fld "$M" kind) in skeleton) w='new skeleton' ;; step) w="new step $(fld "$M" step)" ;; fix) w="new fix $(fld "$M" fix)" ;; note) w="note $(fld "$M" ticket)" ;; *) w='new reached' ;; esac
  [ "$(fld "$M" kind)" != fix ] || for r in $(fld "$M" rows | tr , ' '); do ! lim "$r" || echo "the fix rows moved: $r is now a known limit, and $1 still holds it"; done
  # FP-P3 R3: a note (writer.sh write note <n>) is fresh while due owes `note <n>`; an amendment while it owes `amend <n>` or `note <n>`
  if [ "$(fld "$M" kind)" = note ]; then [ "$2" = "$(fld "$M" ticket)" ] || echo "the ticket work moved: $1 was written as the note of #$(fld "$M" ticket), not posted as one"
  elif [ "$NB" != pending ]; then w="amend $NB"; [ "$2" = "$NB" ] || echo "the ticket work moved: $1 was written as the amendment of #$NB, not posted as one"
  elif [ -n "$2" ]; then echo "the ticket work moved: $1 was written as a new ticket, not the amendment of #$2"; fi
  # BL-B1 R6 (F-54): the work of ticket <n> read by due of that ticket alone
  if [ -n "$2" ]; then printf '%s\n' "$2" > "$T/duen"; DUEL=1; fi
  ( due ) > "$T/dn" 2>&1 || true; grep -qxF "$w" "$T/dn" || { case $w in amend\ *) grep -qxF "note ${w#amend }" "$T/dn" ;; *) false ;; esac; } || echo "the ticket work moved: $1 was written for '$w', which the round no longer owes (due: $(paste -sd ';' "$T/dn" | sed 's/^$/nothing/'))"; }
# FP-P3 R7.1: inputs <step> [--hash], the readiness pass's material for a step started or not, read as a ticket of it reads it: the
# step's line, its rows' inventory lines (the plan's rows of the step less known limits, as a step ticket holds them), the requirements
# and answers they derive from, the decisions in full and the index lines (R1), the architecture's module table, the plan's steps (id,
# name, stage, modules, rows) and the inventory's seam lines; --hash, the fingerprint plan.sh ready records (spec=): the rows' lines,
# the requirements and answers and the decisions in full, less those whose enforced: is `readiness <this step>`, each decision line
# with its label and replaced-by: mark stripped as the commit hook's unlabel strips one. It writes nothing
# Call-cost part 5 (§4.2): inputs --hash-all, every step of the recorded plan's --hash from one load, `<step> TAB <hash>` a line (a step
# whose hash cannot be worked out, an empty hash), the part lib.sh's `model inputs` keeps; inputs --key, what that part reads, its key's
# material: the commit read (applied, or VID_WRITER_AT; a commit is its content: INVENTORY.md, PRD.md, DECISIONS.md, ARCHITECTURE.md),
# the mode, VID_WRITER_AT and VID_WRITER_CLOSED, planner.sh rows's output (what load reads of it), the events' plan-change and
# step-start lines and the plan files they name (PF, stepsec, started), .vid/tw/log, .vid/tw/handed, .vid/tw/named, .vid/budget and
# .vid/tw/settings. `grep -n '\.vid/\|git \|"\$HERE/\|VID_' checks/writer.sh` within load, srows, lim, stepsec, reqs, started and inputs_
# (the merge-base test of rwait reads commits, given by the commit read and .vid/tw/handed)
inkey() { AT=$(applied); AT=${VID_WRITER_AT:-$AT}; echo "at $(git rev-parse -q --verify "${AT:-none}^{commit}" 2>/dev/null || echo none)"
  if manual; then echo manual; else echo auto; fi; echo "wat ${VID_WRITER_AT:+1}"; echo "closed ${VID_WRITER_CLOSED:-}"   # GM M3: the mode read (the applied commit in GitHub manual) is in the key
  if [ -n "${VID_WRITER_AT:-}" ]; then set -- --at "$AT"; else set --; fi
  echo rows; { sh "$HERE/planner.sh" rows "$@" 2>/dev/null || echo failed; } | git hash-object --stdin
  echo events; grep -E '^(plan-change|step-start) ' .vid/metrics-events 2>/dev/null | git hash-object --stdin
  for _kh in $(grep '^plan-change ' .vid/metrics-events 2>/dev/null | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p' | sort -u); do echo "plan $_kh"; mfiles ".vid/plans/$_kh.plan"; done
  echo files; mfiles "$LOG" "$HAND" .vid/tw/named .vid/budget "$SET"; }
hashall() { mkdir "$T/h0"; for _hf in "$T"/*; do [ "$_hf" = "$T/h0" ] || cp -R "$_hf" "$T/h0/"; done; _hb=$T/h0
  for _hs in $(cut -f1 "$T/steps"); do rm -rf "$T/hx"; cp -R "$_hb" "$T/hx"
    set +e; _hh=$(set -e; T=$T/hx; S=$_hs; inputs_ --hash 2> /dev/null | tail -n 1 | cut -c1-12); set -e; printf '%s\t%s\n' "$_hs" "$_hh"; done; rm -rf "$T/hx"; }
inputs_() {
  awk -F'\t' -v s="$S" '$1 == s { f = 1 } END { exit !f }' "$T/steps" || ref "${S:-(none)} is no step of the recorded plan $PH"
  srows "$S" | while IFS= read -r r; do lim "$r" || echo "$r"; done > "$T/ids"; stepsec "$S"; reqs
  if [ "${1:-}" = --hash ]; then
    awk -F'|' -v s="$S" '{ for (i = 2; i <= NF; i++) { f = $i; gsub(/^[ \t]+|[ \t]+$/, "", f); gsub(/[ \t]+/, " ", f); if (f == "enforced: readiness " s) next } print }' "$T/decs" |
      awk -F'|' '{ o = ""; n = 0; for (i = 1; i <= NF; i++) { f = $i; sub(/^[ \t]+/, "", f); if (f ~ /^(applies-to|scope|replaced-by):/) continue; o = (n++ ? o "|" : "") $i } sub(/[ \t]+$/, "", o); print o }' > "$T/hd"
    { echo '# rows'; cat "$T/rl"; echo '# requirements'; cat "$T/items"; echo '# answers'; cat "$T/ans"; echo '# decisions'; cat "$T/hd"; } | git hash-object --stdin | cut -c1-12; return 0; fi
  pr() { printf '\n## %s\n\n' "$1"; if [ -s "$2" ]; then cat "$2"; else echo none; fi; }
  sed -n 1p "$T/sl" > "$T/i1"; printf '# Readiness inputs of step %s, plan %s\n' "$S" "$PH"; pr 'The step' "$T/i1"; pr 'Rows' "$T/rl"; pr 'Requirements' "$T/items"; pr 'Answers' "$T/ans"
  pr 'Decisions in full' "$T/decs"; pr 'Decisions as index lines' "$T/decx"
  awk '/^[ \t]*\|/ { if (!col) { n = split($0, c, "|"); for (k = 2; k < n; k++) { x = c[k]; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x == "Module") col = 1 } if (!col) next; done = 1 } if (col) print; next } col { exit }' "$T/arch" > "$T/i2"
  pr 'Modules' "$T/i2"
  while IFS='	' read -r i n m b r k; do st=$(awk -F'\t' -v r="${r%% *}" '$1 == r { print $5; exit }' "$T/rows"); printf 'step %s | name: %s | stage: %s | modules: %s | rows: %s\n' "$i" "$n" "${st:--}" "${m:--}" "${r:--}"; done < "$T/steps" > "$T/i3"
  pr 'The plan'"'"'s steps' "$T/i3"
  awk -F'|' '{ k = $1; gsub(/^[ \t]+|[ \t]+$/, "", k); if (k == "seam") print }' "$T/inv" > "$T/i4"; pr 'Seams' "$T/i4"; }

CMD=${1:-}; [ $# -gt 0 ] && shift
case "$CMD" in
  gate) case ${1:-} in ''|task) ;; *) die 'usage — sh checks/writer.sh gate [task]' ;; esac
    if gate "${1:-}"; then if [ "${1:-}" = task ]; then echo "writer: gate open for a task — $R, $S"; else echo "writer: gate open — the plan ratified, the owner's go, $R, $S, open-tickets: ${L:-no limit}"; fi; else sed 's/^/writer: gate — /' "$T/why"; exit 1; fi ;;
  write) WT=''; case ${1:-} in task) WT=task ;; amend) ! istask "${2:-}" || WT=task ;; esac   # a task's gate is the settings alone
    gate $WT || { sed 's/^/ViD writer: refused — the gate: /' "$T/why" >&2; exit 1; }
    load; EXP=$(awk '$1 == "export" { v = $2 } END { print v }' "$T/lg"); [ -n "$EXP" ] || ref 'no export yet — sh checks/github.sh spec-export first'
    if [ "${1:-}" = note ]; then ! manual || ref 'a note is GitHub auto'"'"'s alone: in GitHub manual an amendment is owed on rows alone'; note_ "${2:-}"; exit 0; fi   # FP-P3 R3; GM-2 T6, GM M5: in GitHub manual an amendment is owed on rows alone
    if [ "${1:-}" = task ]; then K=task; AMC=''; AMW=''; NUM=pending; TTO=-; case "$#:${3:-}" in 2:) ;; 4:--to) TTO=${4:--} ;; *) die 'usage — sh checks/writer.sh write task <key> [--to <token|->]' ;; esac
      tparse "$2"; [ -z "$(tkey "$2")" ] || ref "$2 is published already, #$(tkey "$2"): change its file and amend it (tw-hand amend $(tkey "$2")), or give other work its own key"
      BASE=$(awk "$KV"' $1 == "sync" { v = kv("main") } END { print v }' "$T/lg"); F=$OUT/task-$2.md
    elif [ "${1:-}" = amend ]; then AMC=''; if [ "${3:-}" = --cause ]; then AMC=$(printf '%s\n' "${4:-}" | tr '\t\n' '  ' | awk "$MPF"' { sub(/ $/, ""); print unpath($0, 1) }'); [ -n "$AMC" ] || die 'write amend <n> --cause takes a line'; fi   # GM-2 T5; GM-4 K1: in either mode; TDL-12: with no path of this machine
      if [ -n "$WT" ]; then K=task; tamend "$2"; else amendset "${2:-}"; fi; F=$OUT/amend-$2.md; else newset "${1:-}" "${2:-}"; F=$OUT/$K-${2:-$S}.md; fi
    [ "$K" = skeleton ] || [ -n "$(sv eng)" ] || noeng   # GM-4 F16
    # v0.26.10.28.2 (R3): a base is a commit; none, an empty code repository, the skeleton's alone: DevAgent starts main
    case $BASE in none) [ "$K" = skeleton ] || ref "no base: the code repository is empty, and only the skeleton starts main" ;; ''|*[!0-9a-f]*) ref "no base: the code repository's main is not known${BASE:+ ($BASE)} (sh checks/github.sh tw-sync first)" ;; esac
    if [ -n "$WT" ]; then tticket "$F"; else ticket "$F"; fi; echo "$F"; check "$F"; if [ -s "$T/ref" ]; then sed 's/^/ViD writer: check refused — /' "$T/ref" >&2; exit 1; fi ;;
  check) [ -f "${1:-}" ] || die 'usage — sh checks/writer.sh check <file>'; check "$1"
    if [ -s "$T/ref" ]; then sed 's/^/writer: check refused — /' "$T/ref"; exit 1; fi; echo "writer: check passed — $1" ;;
  words) [ -f "${1:-}" ] || die 'usage — sh checks/writer.sh words <file>'; wordsck "$1"; [ ! -s "$T/ref" ] || { cat "$T/ref"; exit 1; } ;;   # a message's words (checks/tell.sh)
  parts) [ -f "${1:-}" ] && [ -n "${2:-}" ] && [ -n "${3:-}" ] || die 'usage — sh checks/writer.sh parts <file> <issue> <dir>'; parts_ "$1" "$2" "$3" ;;
  due) case ${1:-} in ''|--why) ;; *) die 'usage — sh checks/writer.sh due [--why]' ;; esac
    due_() { load; due; [ "${1:-}" != --why ] || why_; }; dpart due "${1:-} at=$(git rev-parse -q --verify "${VID_WRITER_AT:-HEAD}^{commit}" 2>/dev/null)" '' due_ "$@" ;;   # GM-4 F7; call-cost part 6: a part of the call, subject the commit VID_WRITER_AT resolves to
  topup) for _v in "${1:-x}" "${2:-x}"; do case $_v in *[!0-9]*) die 'usage — sh checks/writer.sh topup <added> <tests>' ;; esac; done   # GM-2 T6: the size flag, one rule
    if [ "$1" -gt 5 ]; then echo "$1 added, more than 5"; elif [ $(($1 * 5)) -gt "$2" ]; then echo "$1 added to $2, more than a fifth"; fi ;;
  where) load; where_ "${1:-}" ;;   # 0.26.10.29.2 (R3, R11)
  handovers) for _a; do case $_a in ''|*[!0-9]*) die 'usage — sh checks/writer.sh handovers [<n>…]' ;; esac; done
    load; [ $# -eq 0 ] || dueset "$@"; due > /dev/null; cat "$T/ho" ;;   # 0.26.10.29.2 (R3); BL-B1 R6: of the tickets named alone
  cause) load; EXP=$(awk '$1 == "export" { v = $2 } END { print v }' "$T/lg"); : > "$T/tell"; ( amendset "${1:-}" ) > /dev/null 2>&1 || true; grep '^Cause: ' "$T/tell" || true ;;   # 0.26.10.29.2 (R11): an amendment's causes, for a withdrawal no plan change made
  name) load; NS=${1:-}; NI=${2:-}; [ -n "$NS" ] && [ -n "$NI" ] || die 'usage — sh checks/writer.sh name <step> <D-id,…>'   # 0.26.10.29.5 (DP-1 R5)
    awk -F'\t' -v s="$NS" '$1 == s { f = 1 } END { exit !f }' "$T/steps" || ref "$NS is no step of the recorded plan $PH"
    NL=''; for d in $(printf '%s\n' "$NI" | tr ', ' '\n\n' | grep -v '^$' || true); do case $d in D-*[!0-9]*|D-) ref "unknown decision id: $d (not in DECISIONS.md at $AN)" ;; D-*) ;; *) ref "unknown decision id: $d (not in DECISIONS.md at $AN)" ;; esac; awk -v d="- **$d**" 'index($0, d) == 1 { f = 1 } END { exit !f }' "$T/dec" || ref "unknown decision id: $d (not in DECISIONS.md at $AN)"; NL="$NL${NL:+,}$d"; done
    [ -n "$NL" ] || die 'usage — sh checks/writer.sh name <step> <D-id,…>'; printf '%s %s\n' "$NS" "$NL" >> .vid/tw/named; echo "writer: named $NL for $NS" ;;
  pending) load; pendreach; for r in $REACH; do printf '%s %s\n' "$r" "$(stepof "$r" | grep . || echo -)"; done ;;   # v0.26.10.26.7 (R9): the reached rows no ticket holds yet, `<row> <step>`
  fresh) [ -f "${1:-}" ] && [ -f "${1%.md}.meta" ] || die 'usage — sh checks/writer.sh fresh <file> [<n>]'; load; fresh "$1" "${2:-}" > "$T/fr"
    if [ -s "$T/fr" ]; then sed 's/^/writer: stale — /' "$T/fr"; exit 1; fi; echo "writer: fresh — $1" ;;
  inputs) case ${1:-} in --key) [ $# -eq 1 ] || die 'usage — sh checks/writer.sh inputs --key'; inkey; exit 0 ;;   # call-cost part 5
      --hash-all) [ $# -eq 1 ] || die 'usage — sh checks/writer.sh inputs --hash-all'; RO=1; load; hashall; exit 0 ;; esac
    S=${1:-}; [ -n "$S" ] && { [ $# -eq 1 ] || { [ $# -eq 2 ] && [ "$2" = --hash ]; }; } || die 'usage — sh checks/writer.sh inputs <step> [--hash]'   # FP-P3 R7.1
    RO=1; load; inputs_ "${2:-}" ;;
  ptr) [ $# -eq 0 ] || die 'usage — sh checks/writer.sh ptr'; printf '%s\n' "$PTRF" ;;   # GM-4 F10: ptr and unptr, for next.sh's awk; reads and writes nothing
  *) die "unknown subcommand ${CMD:-(none)} — gate, write, check, parts, due, topup, pending, fresh, where, cause, handovers, name, inputs, ptr" ;;
esac
exit
