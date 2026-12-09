#!/bin/sh
# Purpose: ViD above one system (docs/specs/ECOSYSTEM.md, EC-1 to EC-11): the hub, one repository of plain files the ecosystem
# owner governs, read through a local mirror; the system's pin, the `vid-ecosystem` block of ARCHITECTURE.md (EC-2); STAGES.md's
# `outside:` lines (EC-4). Run at the top of the system's repository (the project). The one file that writes .vid/hub/; its GitHub
# calls go through checks/github.sh's hub subcommands alone (hub-list, hub-fetch, hub-comments, hub-comment), each on the hub alone.
# The mode is ViD's own: develop (no `mode: tickets` in .vid/RUN-STATE.md), GitHub auto or GitHub manual (lib.sh's manual).
# The hub's name: the block's `ecosystem: <owner/repo>`; with no block (the ecosystem folder), .vid/ecosystem's `hub: <owner/repo>`.
# The mirror: in both GitHub modes .vid/hub.git, bare, fetched by github.sh hub-fetch (refs/hub/main the hub's main as last fetched,
# refs/hub/pr/<n> each open pull request's head); in develop the owner's own clone, .vid/ecosystem's `clone: <path>` (relative to
# the project's top, or absolute), its refs/heads/main, fetched by the owner. `impact #<n>` and `accept` fetch into .vid/hub.git in
# every mode (ECOMIRROR=fetched points hg there in develop too). A project with no block, no `outside:` line and no .vid/ecosystem
# is not concerned: nothing here runs for it.
# Records:
#   .vid/ecosystem   the owner's setting, `key: value` lines: `clone: <path>` (develop), `hub: <owner/repo>` (the ecosystem folder)
#   .vid/hub/seen    (tab) `main <40 hex>`, then `pr <n> <head 40 hex> <base 40 hex>` a line per open pull request, the newest listing
#   .vid/hub/log     (tab, appended, first field the UTC time YYYY-MM-DDTHH:MM:SSZ) baseline <main> | judged <main> | pending <main>
#                    <path> <cited commit> | answered <main> <path> | drop <main> <path> <words> | judged-pr <n> <head> fine|breaks
#                    <why> | posted <n> <head> | accepted <n> <head> <words>; commits whole. Saved and restored with the records
#                    (github.sh state-save, state-restore), with .vid/hub/seen; the mirror is not (it is fetched again)
#   .vid/round/hub   what moved on the hub since the last judged commit, written by `read` when something moved (EC-3.3)
# The six forms of the hub ViD reads (EC-1), each line one record, `|`-separated, dates YYYY-MM-DD; any other hub file is read by
# no line of ViD's. `parse` prints each form's records as tab lines, first field the record's kind; a line of a form that does not
# parse is `unread <path>:<line> — <why>` and skipped, the rest read (nothing stops for it). A line opening with a form's key must
# parse; any other line of a form is free text, read by no line of ViD's (an index excepted, which holds nothing else):
#   interfaces/<id>/interface.md   provider <system> · version v<n> <drafted|published|retired> <date|-> <due|-> <served-until|->
#                                  · defined-at v<n> <40 hex> <REQ ids> · contract v<n> <link> · row v<n> <the row in force>
#                                  (its id's row as `prd.sh --effective` prints PRD.md at defined-at's commit, no AMENDED; a
#                                  `REQ-n AMENDED | …` line is free text) (under each version line, in order: defined-at:,
#                                  contract:, then the rows defined-at: names)
#                                  · the version's vid-contract block, a copy of its provider's, read whole after its defined-at:
#                                  line, its records as the block's below (none of its lines an interface.md line); unread when
#                                  it comes before its version's defined-at:, names another interface or version, or is a second
#   systems/<name>/system.md       gate <id> <due date> open - - · gate <id> <due date> met <date> <link>
#   systems/<name>/index.md        index <system> <commit> (or `index - hand`, a hand-written copy), then the block's records
#                                  and the outside: lines' records, as below
#   outside/<name>.md              steward <system> · notice <date> <what> <effective date> <link>
#   decisions/E-NNN.md             decision E-NNN (read whole, as a record to cite)
#   ECOSYSTEM.md                   person <role> <system> <system>… (its person lines; its other lines the hub's rules in words)
# The block (EC-2, ARCHITECTURE.md's ```vid-ecosystem fence; `parse block`): ecosystem <owner/repo> · system <name> · provides
# <id> v<n> <REQ ids> · consumes <id> v<n> <package> <lowest release> <SEAM ids> <link> · consumes-outside <name> <SEAM ids> <link>
# (`ecosystem:` and `system:` once each; a link is a blob link into the hub at a 40-hex commit; a pin may name no package,
# `consumes: <id> v<n> via SEAM-a — <link>`, its package and lowest release then `-`).
# The contract blocks (ARCHITECTURE.md's ```vid-contract fences, one per interface version, beside the vid-ecosystem block; their
# records after the vid-ecosystem block's): vc-interface <id> v<n> · vc-operation <id> v<n> <name> · vc-message <id> v<n> <name> ·
# vc-example <id> v<n> <EX-n> <name>. A blank line is skipped, a line starting with a space or a tab is free text; every other line
# is `interface: <id> v<n>` (once, before the others), `operation <name>[ — <words>]`, `message <name>[ — <words>]` or `example
# EX-<n> | <name>`; each name once, each operation and message with an example, each example naming one of them, each example id
# once; no two blocks of a file for one version; each block's version named by a provides: or consumes: line of the same file's
# vid-ecosystem block (a block in a file with none is unread). A block whose interface: a provides: line names is the system's own;
# one a consumes: line names is a copy of the hub's. An example's text: its example line and the free lines under it.
# STAGES.md's outside: lines (EC-4.1, inside the vid-stages block; `parse outside`): outside <n> version <id> v<n> <cite> ·
# outside <n> gate <system> <id> <cite>, for `outside: STAGE-n needs <id> v<n> published — <cite>` and `outside: STAGE-n needs
# gate <system>/<id> met — <cite>`; a stage the block does not hold is unread.
# Usage:
#   sh checks/ecosystem.sh parse <hub path> [<file>] | parse block [<file>] | parse outside [<file>] | parse --all [<commit>]
#        the shared parsers, read only: a hub form from <file>, else from the mirror at the hub's main; the block from <file>,
#        else ARCHITECTURE.md (the contract blocks' records after it); the outside: lines from <file>, else STAGES.md; --all every
#        read form on the mirror at <commit> (the hub's main when none), each record prefixed `<path> TAB`, an unread line as it
#        is. Exit 0; 1 refused (no such file, a path no form names, no mirror)
#   sh checks/ecosystem.sh parse contract <id> v<n> <file>|@<commit>
#        the vid-contract block of that interface version, printed verbatim, fences included (carriage returns removed): from a
#        file named interface.md, the first block under that version's line; from any other file, the block whose interface: is
#        `<id> v<n>`; @<commit>, interfaces/<id>/interface.md on the mirror at that commit. Exit 1, nothing printed, with none
#   sh checks/ecosystem.sh status <step> | status --stage <n>
#        EC-4.2, offline: a line per unmet outside: line of the step's stage (planner.sh steps' stage), `unmet <id> v<n> not
#        published (hub <main12>)` or `unmet gate <system>/<id> not met (hub <main12>)`; nothing when every one is met or there
#        are none. Met reads the mirror at the seen main (develop: the clone's main): a version while its line is `published`
#        (with or without served-until), a gate while its line is `met`; drafted, retired, a missing file or line: unmet. Exit 0
#   sh checks/ecosystem.sh index
#        EC-1.3: systems/<name>/index.md as it is generated now, on stdout: its first line `<!-- vid: generated from <system> at
#        <commit>; do not edit -->` (<commit> the newest commit of HEAD's history that changed the block or the outside: lines),
#        then the block verbatim, its fences with it, then the outside: lines verbatim. Refused with no block at HEAD
#   sh checks/ecosystem.sh court [<file>]
#        EC-2.2, the court, offline: the vid-ecosystem block of <file>, else of the staged ARCHITECTURE.md (the working tree's
#        outside a repository), its form alone — ecosystem: and system: once each, every other line a provides: or consumes:
#        line of EC-2's form, each link a hub blob link at a 40-hex commit into the block's ecosystem:; and each vid-contract
#        block's form, as above, its version named by the same file's vid-ecosystem block. Silent with no block (not concerned)
#        and on a good one; refused (exit 1) with one `ECOSYSTEM  <path>:<line> — <why>` line per bad line.
#        The pre-commit hook runs it beside the stage court when ARCHITECTURE.md is staged
#   sh checks/ecosystem.sh check <candidate folder>
#        EC-5.2, offline: a candidate folder of hub paths (what a proposal puts on the hub) against the pins — every consumes:
#        line of a systems/*/index.md on the mirror's hub main or in the folder itself. One line per refusal, exit 1 on any:
#        `retire <id> v<n> — pinned by <index path>…` (a pinned version made retired), `remove <id> v<n> — pinned by …` (a
#        pinned version of main's interface.md missing from the folder's), `served-until <id> v<n> <main's date|none> -> <date>
#        — pinned by …` (a pinned version's served-until moved earlier, or set where main had none), `example <id> v<n> <EX-n>
#        changed|removed — a published example is kept; a changed promise is a new version` (a version published on main that
#        the folder still holds and does not retire, whose vid-contract block's example the folder's block for that version
#        lacks or words otherwise), `unread <path>:<line> — <why>` for a line of EC-1's forms in the folder that does not
#        parse, and, for each interface a provides: line of ARCHITECTURE.md's block names, each version whose defined-at commit
#        the project holds: `row <id> v<n> — not the row in force at <c12>` (a row line other than its id's row in force at that
#        commit, as `prd.sh --effective` prints it) and `row <id> v<n> — missing` (a defined-at id with no row line). Nothing
#        printed, exit 0, when none holds; a path no form names is not read
#   sh checks/ecosystem.sh read
#        EC-3.2, 3.3, 3.6: the one reading of the hub. GitHub modes: github.sh hub-list (two GETs); equal to .vid/hub/seen with
#        the mirror holding it, quiet (nothing fetched, .vid/round/hub not written); else github.sh hub-fetch of the main and
#        every open pull request, .vid/hub/seen and .vid/round/hub written. Develop: the clone's main, no network call, no pull
#        requests. No baseline at all: this read's main, `hub-baseline <main12>` once, nothing listed on main. Prints, a line
#        each: `hub-baseline <main12>`, `hub-changed <main>` (the main not judged), `hub-proposal #<n> <head12>` (a head not
#        judged), then the standing lines `hub-pending <main12> <path>`, `eco-due <id> v<n> <date>`, `eco-index`, `eco-provides
#        <id> v<n> [<why>]`, `eco-seam <SEAM-id or STAGE-n> <why>`, `unread <path>:<line> — <why>`. No hub named: nothing.
#        eco-provides, a line per provided version and reason: bare, the row in force of a REQ it names (prd.sh --effective) differs between its defined-at commit and HEAD; `its
#        contract block differs from the hub's copy at <main12>`; `the hub serves it for <system>; no provides: line names it` (a
#        version published on main in an interface this system provides); `no vid-contract block in ARCHITECTURE.md`. eco-seam
#        also, per pin, keyed by its first via seam: `contract copy of <id> v<n> differs from the hub at <pin12>` or `… is missing;
#        the hub at <pin12> holds one` (the block at the pin's commit, when the mirror holds it); and per seam row of a member
#        system (its `peer: <member>|outside`, members the systems/<name>/ folders and the providers on main): `names no peer:`,
#        `peer: <x> is neither a member nor outside`, `reaches member <m>; no pin of its interfaces names it` (unless its purpose
#        names a version this system provides), `its peer is <p>, but <id> is provided by <provider>` or `… but outside/<name> is
#        an outside system`. Exit 0; 1 refused (the hub not listed or fetched; develop with no clone:)
#   sh checks/ecosystem.sh judged <main> [--pending <path>…] [--answered <path>] [--drop <path> "<words>"]
#        EC-3.4: <main> (a commit the mirror holds) judged, once; each --pending path recorded with the commit holding its blob
#        (a deleted path: the first parent of the commit that deleted it, along main's first-parent history), standing as
#        hub-pending until --answered (vid-incorporate's landing) or --drop with the owner's words; those two refused for a
#        path not pending at <main>. Exit 0; 1 refused
#   sh checks/ecosystem.sh baseline
#        EC-9.2: join's record of the hub's main it read (GitHub modes: one GET, the main fetched; develop: the clone's main),
#        `baseline <main>` in .vid/hub/log; a baseline that stands is kept. Exit 0; 1 refused
#   sh checks/ecosystem.sh judged-pr #<n> <head> fine|breaks "<why>"
#        EC-3.4, EC-7.3.2: `judged-pr <n> <head> fine|breaks <why>` appended to .vid/hub/log (a break's why "<what> because <why>");
#        in GitHub auto posted on the hub's pull request, `ViD <system> at <head12>: fine` or `… breaks <why>`, then `posted <n>
#        <head>`; in GitHub manual and develop recorded alone. The same verdict again records nothing new
#   sh checks/ecosystem.sh impact <candidate folder> | impact #<n> [post]
#        EC-7.1, 7.2: a payload against the hub's main (develop: the clone's; the GitHub modes: .vid/hub.git's last fetched), or a
#        hub pull request at its head against its base (listed, fetched into .vid/hub.git in every mode, develop included, its
#        comments read). Prints `impact <payload|#n at <head12>> on <base12>: …`, a `file <added|changed|deleted> <path>` line each
#        (pages/ left out), `change …` lines, `system <name> — <why>; …` for each system an index at the base names (pins the
#        interface, waits on the changed version or gate by an outside: line, cites the changed outside/ file), `hard-break <what> —
#        <why>` for EC-5.2's (a pinned version retired, removed or its served-until moved earlier, pins at the base or in the change's
#        own indexes; a line of a read form that does not parse), and `verdict <name> fine|breaks — <why>|not judged` from the
#        comments naming the head (a system with none: not judged, never fine; this system's verdict recorded and not posted shown
#        so). post: this system's recorded verdict at the head posted once, then `posted`
#   sh checks/ecosystem.sh lay [--n <n>] <candidate folder> <dir>
#        EC-6.4, the hand form: the candidate's files at their hub paths and the page pages/vid-eco-<system>-<n>.html (impact's
#        result and each file's difference) laid out in a new or empty <dir>; nothing sent. <n> past this system's pages on the hub's
#        main (eco-propose passes its own). A candidate holding pages/ or an interface's changes/, or changing nothing, is refused
#   sh checks/ecosystem.sh accept #<n> [<head12> "<words>"]
#        EC-8, the ecosystem owner's verb, the hub alone, in every mode (develop's stated exception): hub-list, hub-fetch <n> into
#        .vid/hub.git (develop too), hub-comments; check and impact on the pull request's files at its head (a candidate folder)
#        against the hub's main as fetched (ECOMIRROR=fetched, ECOMAIN=<main>), an interface file deleted while an index pins it
#        refused as check refuses a removal. Alone: the page (what the change is and whether its merge is a ratification, the
#        schema difference, each system breaks, fine or not judged by the comments naming the head alone, impact's lines,
#        check's result) and `To accept it: /vid:vid-ecosystem accept #<n> <head12> "<your words>"`; exit 0. With the owner's
#        words at that head: refused and the page shown again when the head moved, on a hard break, or when hub-list --main
#        shows the main moved since the check; else github.sh hub-merge at that head (--admin with .vid/ecosystem's
#        `bypass: yes`), `accepted <n> <head> <words>` in .vid/hub/log, the words and the page posted (hub-comment). Exit 0; 1 refused
#   sh checks/ecosystem.sh landscape [<commit>]
#        EC-9.1.2: the Mermaid C4 diagram of the hub's files at <commit> (the hub's main when none): ECOSYSTEM.md's people, each
#        system (what it provides, its first version and defining rows, its gates), the outside systems and their stewards, the
#        pins as arrows; printed, never committed. Refused with no hub named or no mirror of it
# serves: both (develop and ticket mode, every GitHub mode)
set -u
IFS='
'
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # put, manual
die() { echo "ViD ecosystem: refused — $*" >&2; exit 1; }
usage() { sed -n '/^# Usage:/,/^# serves:/p' "$0" | sed '1d;$d;s/^#   /    /' | { echo 'ViD ecosystem: usage —'; cat; } >&2; exit 2; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT

# ---- the shared helpers (lane 0) ----
# ecomode: develop, auto or manual — ViD's own mode (develop: RUN-STATE has no `mode: tickets`)
ecomode() { if [ "$(sed -n 's/^mode:[[:space:]]*//p' .vid/RUN-STATE.md 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')" != tickets ]; then echo develop
  elif manual; then echo manual; else echo auto; fi; }
# ekey <key>: .vid/ecosystem's value of `<key>:`, trimmed
ekey() { sed -n "s/^$1:[[:space:]]*//p" .vid/ecosystem 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//'; }
# hubname: the block's ecosystem: (ARCHITECTURE.md), else .vid/ecosystem's hub:; nothing when neither names one
hubname() { _h=''; [ ! -f ARCHITECTURE.md ] || _h=$(parse_block ARCHITECTURE.md ARCHITECTURE.md | awk -F'\t' '$1 == "ecosystem" { print $2; exit }')
  [ -n "$_h" ] || _h=$(ekey hub); printf '%s\n' "$_h" | grep -E '^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$' || true; }
# clonedir: develop's clone, .vid/ecosystem's clone: (relative to the project's top, or absolute); nothing when unset
clonedir() { _c=$(ekey clone); [ -n "$_c" ] || return 0; case $_c in /*) printf '%s\n' "$_c" ;; *) printf '%s/%s\n' "$(pwd)" "$_c" ;; esac; }
# hg <git arguments…>: git on the mirror — .vid/hub.git in both GitHub modes, the clone in develop (ECOMIRROR=fetched: .vid/hub.git
# in develop too, for impact #<n> and accept); non-zero when there is none
hg() { if [ "$(ecomode)" = develop ] && [ "${ECOMIRROR:-}" != fetched ]; then _cd=$(clonedir); [ -n "$_cd" ] && [ -d "$_cd" ] || return 1; git -C "$_cd" "$@"
  else [ -d .vid/hub.git ] || return 1; git --git-dir=.vid/hub.git "$@"; fi; }
# seenmain: the hub's main at the newest listing (.vid/hub/seen), nothing when none
seenmain() { awk -F'\t' '$1 == "main" && length($2) == 40 { print $2; exit }' .vid/hub/seen 2>/dev/null || true; }
# hubmain: the hub's main the mirror is read at — develop: the clone's main; GitHub modes: the seen main, when the mirror holds it.
# Nothing when there is none
# ECOMAIN=<commit> (lane C2): the main accept fetched, which check and impact then read (EC-8.1)
hubmain() { if [ -n "${ECOMAIN:-}" ]; then printf '%s\n' "$ECOMAIN"; elif [ "$(ecomode)" = develop ] && [ "${ECOMIRROR:-}" != fetched ]; then hg rev-parse -q --verify 'refs/heads/main^{commit}' 2>/dev/null || true
  else _m=$(seenmain); [ -n "$_m" ] && hg cat-file -e "$_m^{commit}" 2>/dev/null && printf '%s\n' "$_m" || true; fi; }
# hubshow <commit> <path>: the file at that commit of the mirror; non-zero when it is not there
hubshow() { hg cat-file -e "$1:$2" 2>/dev/null && hg show "$1:$2"; }
# inforce <commit>: the project's rows in force at that commit, as `prd.sh --effective` prints them for its PRD.md (the machine
# block alone, the latest row per id, AMENDED taken off); nothing when the commit holds no PRD.md. Kept per commit in $W
inforce() { _ef=$W/inforce-$1; if [ ! -f "$_ef" ]; then : > "$_ef"
    if git cat-file -e "$1:PRD.md" 2>/dev/null; then git show "$1:PRD.md" | tr -d '\r' > "$W/inforce.prd" && sh "$HERE/prd.sh" --effective "$W/inforce.prd" > "$_ef" 2>/dev/null || : > "$_ef"; fi; fi
  cat "$_ef"; }

# The parsers. Each reads a file, prints records as tab lines, and an unread line for a line that does not parse.
# PAWK: their common functions; P is the path the unread lines name
PAWK='function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function bad(why) { printf "unread %s:%d — %s\n", P, NR, why }
function isdate(s,   m, d) { if (s !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) return 0; m = substr(s, 6, 2) + 0; d = substr(s, 9, 2) + 0; return m >= 1 && m <= 12 && d >= 1 && d <= 31 }
function ishex(s) { return length(s) == 40 && s !~ /[^0-9a-f]/ }
function isver(s) { return s ~ /^v[1-9][0-9]*$/ }
function isid(s) { return s ~ /^[A-Za-z0-9][A-Za-z0-9._-]*$/ }
function islink(s) { return s ~ /^https?:\/\/[^ \t]+$/ }
function isrepo(s) { return s ~ /^[A-Za-z0-9._-]+\/[A-Za-z0-9._-]+$/ }
function seams(s,   n, a, i) { n = split(trim(s), a, /[ \t]+/); if (n < 1) return 0; for (i = 1; i <= n; i++) if (a[i] !~ /^SEAM-[0-9]+$/) return 0; return 1 }
function reqs(s,   n, a, i) { n = split(trim(s), a, /[ \t]+/); if (n < 1) return 0; for (i = 1; i <= n; i++) if (a[i] !~ /^(REQ|INV)-[0-9]+$/) return 0; return 1 }
function words(s) { gsub(/[ \t]+/, " ", s); return trim(s) }
# dash(s): s cut at its first " — ", the part before in L, the part after in R; 0 when it has none
function dash(s,   i) { i = index(s, " — "); if (!i) return 0; L = trim(substr(s, 1, i - 1)); R = trim(substr(s, i + length(" — "))); return 1 }
# hublink(s): a blob link into a GitHub repository at a 40-hex commit, its repository in LR
function hublink(s,   r, c) { if (s !~ /^https:\/\/github\.com\/[A-Za-z0-9._-]+\/[A-Za-z0-9._-]+\/blob\/[0-9a-f]+\/[^ \t?#]+$/) return 0
  r = substr(s, 20); LR = r; sub(/\/blob\/.*/, "", LR); c = substr(r, length(LR) + 7); c = substr(c, 1, index(c, "/") - 1); return ishex(c) }
# blk(l): one line of the block (EC-2): OUT its record, else WHY
function blk(l,   v, a, n, i, sm) { OUT = ""; WHY = ""; l = trim(l)
  if (l ~ /^ecosystem:/) { v = trim(substr(l, 11)); if (NE++) WHY = "a second ecosystem: line"; else if (!isrepo(v)) WHY = "ecosystem: names no <owner/repo>"; else { OUT = "ecosystem\t" v; HUB = v }; return }
  if (l ~ /^system:/) { v = trim(substr(l, 8)); if (NS++) WHY = "a second system: line"; else if (!isid(v)) WHY = "system: names no system"; else OUT = "system\t" v; return }
  if (l ~ /^provides:/) { v = trim(substr(l, 10)); if (!dash(v)) { WHY = "provides: has no \" — \" before its requirements"; return }
    n = split(L, a, /[ \t]+/); if (n != 2 || !isid(a[1]) || !isver(a[2])) { WHY = "provides: is not <id> v<n> — REQ-a[ REQ-b …]"; return }
    if (!reqs(R)) { WHY = "provides: names no REQ ids after \" — \""; return }; OUT = "provides\t" a[1] "\t" a[2] "\t" words(R); return }
  if (l ~ /^consumes:/) { v = trim(substr(l, 10)); if (!dash(v)) { WHY = "consumes: has no \" — \" before its hub link"; return }
    if (!hublink(R)) { WHY = "consumes: cites no hub blob link at a 40-hex commit"; return }; LK[NR] = LR
    i = index(L, " via "); if (!i) { WHY = "consumes: names no seam (via SEAM-a)"; return }; sm = trim(substr(L, i + 5)); v = trim(substr(L, 1, i - 1))
    if (!seams(sm)) { WHY = "consumes: via names no SEAM ids"; return }
    if (v ~ /^outside\//) { v = substr(v, 9); if (!isid(v)) { WHY = "consumes: outside/<name> names no outside system"; return }; OUT = "consumes-outside\t" v "\t" words(sm) "\t" R; return }
    n = split(v, a, /[ \t]+/); if (n == 2 && isid(a[1]) && isver(a[2])) { OUT = "consumes\t" a[1] "\t" a[2] "\t-\t-\t" words(sm) "\t" R; return }   # no package named
    if (n != 5 || !isid(a[1]) || !isver(a[2]) || a[3] != ">=") { WHY = "consumes: is not <id> v<n> >= <package> <lowest release> via SEAM-a[ SEAM-b …], nor <id> v<n> via SEAM-a, nor outside/<name> via SEAM-a"; return }
    OUT = "consumes\t" a[1] "\t" a[2] "\t" a[4] "\t" a[5] "\t" words(sm) "\t" R; return }
  WHY = "not a line of the vid-ecosystem block (ecosystem:, system:, provides:, consumes:)" }
# blkend(start): the checks of the block as a whole at its end: ecosystem: and system: once each; every link into the hub it names
function blkend(start,   k) { if (!NE) printf "unread %s:%d — the block has no ecosystem: line\n", P, start; if (!NS) printf "unread %s:%d — the block has no system: line\n", P, start
  if (HUB != "") for (k in LK) if (LK[k] != HUB) printf "unread %s:%d — consumes: cites %s, not the hub %s\n", P, k, LK[k], HUB }
# need(l): one outside: line (EC-4.1): OUT its record, else WHY; ST the stage it names
function need(l,   v, a, n, g) { OUT = ""; WHY = ""; ST = ""; v = trim(substr(trim(l), 9))
  if (!dash(v) || R == "") { WHY = "outside: has no \" — <cite>\""; return }
  n = split(L, a, /[ \t]+/); if (a[1] !~ /^STAGE-[0-9]+$/ || a[2] != "needs") { WHY = "outside: is not STAGE-n needs …"; return }; ST = substr(a[1], 7) + 0
  if (n == 5 && isid(a[3]) && a[3] != "gate" && isver(a[4]) && a[5] == "published") { OUT = "outside\t" ST "\tversion\t" a[3] "\t" a[4] "\t" R; return }
  if (n == 5 && a[3] == "gate" && a[4] ~ /^[A-Za-z0-9][A-Za-z0-9._-]*\/[A-Za-z0-9][A-Za-z0-9._-]*$/ && a[5] == "met") { split(a[4], g, "/"); OUT = "outside\t" ST "\tgate\t" g[1] "\t" g[2] "\t" R; return }
  WHY = "outside: is neither STAGE-n needs <id> v<n> published nor STAGE-n needs gate <system>/<id> met" }
# The contract block: vcopen(start) at its opening fence, vcline(l) for each line in it, vcclose() at its end. Its records and
# unread lines gather in VCO, a line each, for the caller to print; VI and VV its interface and version once read
function vcadd(s) { VCO = VCO s "\n" }
function vcbad(n, why) { vcadd(sprintf("unread %s:%d — %s", P, n, why)) }
function vcopen(start) { VCO = ""; VS0 = start; VI = ""; VV = ""; VNI = 0; NVN = 0; NVX = 0; NEL = 0; split("", VN); split("", VNL); split("", VNO); split("", VX); split("", VXL); split("", VXO); split("", HX) }
function vcline(l,   a, n, v, k, nm) {
  if (l ~ /^[ \t]*$/ || l ~ /^[ \t]/) return
  l = trim(l)
  if (l ~ /^interface:/) { v = trim(substr(l, 11)); n = split(v, a, /[ \t]+/)
    if (VNI++) { vcbad(NR, "a second interface: line"); return }
    if (n != 2 || !isid(a[1]) || !isver(a[2])) { vcbad(NR, "interface: is not <id> v<n>"); return }
    VI = a[1]; VV = a[2]; vcadd("vc-interface\t" VI "\t" VV); return }
  if (l ~ /^(operation|message)[ \t]/) { k = (l ~ /^operation/) ? "operation" : "message"; v = trim(substr(l, length(k) + 1)); nm = dash(v) ? L : v
    if (!isid(nm)) { vcbad(NR, k " names no <name> (letters, digits, . _ -), then [ — <words>]"); return }
    if (VI == "") { EL[++NEL] = NR; EK[NEL] = k; return }
    if (nm in VN) { vcbad(NR, "a second line naming " nm); return }
    VN[nm] = k; VNL[nm] = NR; VNO[++NVN] = nm; vcadd("vc-" k "\t" VI "\t" VV "\t" nm); return }
  if (l ~ /^example[ \t]/) { n = split(trim(substr(l, 8)), a, /[ \t]*\|[ \t]*/)
    if (n != 2 || a[1] !~ /^EX-[0-9]+$/ || !isid(a[2])) { vcbad(NR, "example is not EX-<n> | <name>"); return }
    if (VI == "") { EL[++NEL] = NR; EK[NEL] = "example"; return }
    if (a[1] in VX) { vcbad(NR, "a second " a[1] " in the block"); return }
    VX[a[1]] = a[2]; VXL[a[1]] = NR; VXO[++NVX] = a[1]; return }
  vcbad(NR, "not a line of the vid-contract block (interface:, operation, message, example)") }
function vcclose(   i, x, nm) {
  if (VI == "") { if (!VNI) vcbad(VS0, "the vid-contract block has no interface: line"); return }
  for (i = 1; i <= NEL; i++) vcbad(EL[i], "an " EK[i] " line before the block'"'"'s interface: line")
  for (i = 1; i <= NVX; i++) { x = VXO[i]; if (!(VX[x] in VN)) vcbad(VXL[x], x " names " VX[x] ", no operation or message of the block")
    else { vcadd("vc-example\t" VI "\t" VV "\t" x "\t" VX[x]); HX[VX[x]] = 1 } }
  for (i = 1; i <= NVN; i++) { nm = VNO[i]; if (!(nm in HX)) vcbad(VNL[nm], "the " VN[nm] " " nm " has no example") } }
# vcunread(): VCO'"'"'s unread lines alone, its records dropped
function vcunread(   n, a, i, o) { n = split(VCO, a, "\n"); o = ""; for (i = 1; i <= n; i++) if (a[i] ~ /^unread /) o = o a[i] "\n"; return o }'
# parse_block <file> <path>: the vid-ecosystem block of an ARCHITECTURE.md
# (the vid-contract blocks' records and unread lines after the vid-ecosystem block's, each block in turn)
parse_block() { tr -d '\r' < "$1" | awk -v P="$2" "$PAWK"'
  function keep(   k) { k = (VI == "" ? "" : VI " " VV); NB++; BS[NB] = VS0; BK[NB] = k
    if (k != "" && (k in KB)) BO[NB] = vcunread() sprintf("unread %s:%d — a second vid-contract block naming %s\n", P, VS0, k); else { BO[NB] = VCO; if (k != "") KB[k] = 1 } }
  inc && /^```[ \t]*$/ { inc = 0; vcclose(); keep(); next }
  inc { vcline($0); next }
  !inb && !skip && /^```vid-contract[ \t]*$/ { inc = 1; vcopen(NR); next }
  /^```vid-ecosystem[ \t]*$/ { if (seen) { bad("a second vid-ecosystem block"); skip = 1 } else { inb = 1; start = NR; seen = 1 }; next }
  (inb || skip) && /^```[ \t]*$/ { if (inb) blkend(start); inb = 0; skip = 0; next }
  skip || (inb && /^[ \t]*$/) { next }
  inb { blk($0); if (OUT != "") { print OUT; if (OUT ~ /^(provides|consumes)\t/) { split(OUT, q, "\t"); NMD[q[2] " " q[3]] = 1 } } else bad(WHY) }
  END { if (inb) { printf "unread %s:%d — the vid-ecosystem block is not closed\n", P, NR; blkend(start) }
    if (inc) { vcbad(NR, "the vid-contract block is not closed"); vcclose(); keep() }
    for (i = 1; i <= NB; i++) { printf "%s", BO[i]
      if (!seen) printf "unread %s:%d — a vid-contract block in a file with no vid-ecosystem block\n", P, BS[i]
      else if (BK[i] != "" && !(BK[i] in NMD)) printf "unread %s:%d — no provides: or consumes: line of the vid-ecosystem block names %s\n", P, BS[i], BK[i] } }'; }
# parse_outside <file> <path>: the outside: lines of a STAGES.md's vid-stages block, each against the stages the block holds
parse_outside() { tr -d '\r' < "$1" | awk -v P="$2" "$PAWK"'
  /^```vid-stages[ \t]*$/ { ins = 1; next } ins && /^```[ \t]*$/ { ins = 0; next }
  ins && /^[ \t]*STAGE-[0-9]+[ \t]*\|/ { s = trim($0); s = substr(s, 7); sub(/[ \t]*\|.*/, "", s); H[s + 0] = 1; next }
  ins && /^[ \t]*outside:/ { need($0); if (OUT == "") { bad(WHY); next }; n++; O[n] = NR; KO[n] = OUT; KS[n] = ST; next }
  END { for (i = 1; i <= n; i++) { if (KS[i] in H) print KO[i]; else printf "unread %s:%d — STAGE-%s is no stage of the vid-stages block\n", P, O[i], KS[i] } }'; }
# parse_form <kind> <file> <path> [<name>]: one hub form (EC-1); <name> the system an index's folder names
parse_form() { tr -d '\r' < "$2" | awk -v K="$1" -v P="$3" -v NM="${4:-}" "$PAWK"'
  # ivc(): a vid-contract block under a version, closed: its records, or unread when it is out of its place
  function ivc(   w) { w = ""
    if (VC0 == "" || VCP < 2) w = "the vid-contract block comes before its version'"'"'s defined-at: line"
    else if (VI != "" && ((IFID != "" && VI != IFID) || VV != VC0)) w = "the vid-contract block names " VI " " VV ", not " (IFID == "" ? "" : IFID " ") VC0 ", the version it sits under"
    else if (VC0 in VCV) w = "a second vid-contract block under " VC0
    if (w != "") printf "%sunread %s:%d — %s\n", vcunread(), P, VS0, w; else { VCV[VC0] = 1; printf "%s", VCO } }
  K == "interface" && NR == 1 { IFID = ""; if (P ~ /^interfaces\/[^\/]+\/interface\.md$/) { IFID = P; sub(/^interfaces\//, "", IFID); sub(/\/interface\.md$/, "", IFID) } }
  K == "interface" && inc && /^```[ \t]*$/ { inc = 0; vcclose(); ivc(); next }
  K == "interface" && inc { vcline($0); next }
  K == "interface" && /^```vid-contract[ \t]*$/ { inc = 1; vcopen(NR); VC0 = cur; VCP = pos; next }
  K == "interface" && /^provider:/ { v = trim(substr($0, 10)); if (np++) bad("a second provider: line"); else if (!isid(v)) bad("provider: names no system"); else print "provider\t" v; next }
  K == "interface" && /^v[0-9]+[ \t]*\|/ { n = split(trim($0), f, /[ \t]*\|[ \t]*/); ver = f[1]
    if (!isver(ver)) { bad("not a version (v<n>)"); next }; if (ver in VS) { bad("a second " ver " line"); next }
    m = split(f[2], s, /[ \t]+/); d = "-"; due = "-"; su = "-"
    if (s[1] == "drafted" && m == 1 && (n == 2 || (n == 3 && f[3] ~ /^due /))) { if (n == 3) { due = trim(substr(f[3], 5)); if (!isdate(due)) { bad("due names no date (YYYY-MM-DD)"); next } } }
    else if (s[1] == "published" && m == 2 && (n == 2 || (n == 3 && f[3] ~ /^served-until /))) { d = s[2]; if (!isdate(d)) { bad("published names no date (YYYY-MM-DD)"); next }
      if (n == 3) { su = trim(substr(f[3], 14)); if (!isdate(su)) { bad("served-until names no date (YYYY-MM-DD)"); next } } }
    else if (s[1] == "retired" && m == 2 && n == 2) { d = s[2]; if (!isdate(d)) { bad("retired names no date (YYYY-MM-DD)"); next } }
    else { bad("not v<n> | drafted [| due <date>], v<n> | published <date> [| served-until <date>] nor v<n> | retired <date>"); next }
    VS[ver] = 1; cur = ver; pos = 1; split("", DI); print "version\t" ver "\t" s[1] "\t" d "\t" due "\t" su; next }
  K == "interface" && /^defined-at:/ { if (cur == "" || pos != 1) { bad("defined-at: is not right under a version line"); next }
    n = split(trim(substr($0, 12)), a, /[ \t]+/); if (n < 2 || !ishex(a[1])) { bad("defined-at: is not <40-hex commit> REQ-a[ REQ-b …]"); next }
    r = ""; ok = 1; for (i = 2; i <= n; i++) if (a[i] !~ /^(REQ|INV)-[0-9]+$/) { bad("defined-at: names " a[i] ", no requirement id"); ok = 0; break }
    if (!ok) next; for (i = 2; i <= n; i++) { DI[a[i]] = 1; r = r (i > 2 ? " " : "") a[i] }
    pos = 2; print "defined-at\t" cur "\t" a[1] "\t" r; next }
  K == "interface" && /^contract:/ { if (cur == "" || pos != 2) { bad("contract: is not right after a version'"'"'s defined-at: line"); next }
    v = trim(substr($0, 10)); if (!islink(v)) { bad("contract: is not a link"); next }; pos = 3; print "contract\t" cur "\t" v; next }
  K == "interface" && /^(REQ|INV)-[0-9]+[ \t]*\|/ { id = $0; sub(/[ \t]*\|.*/, "", id)
    if (cur == "" || pos < 2) { bad("a requirement row before its version'"'"'s defined-at: line"); next }
    if (!(id in DI)) { bad(id " is not one of " cur "'"'"'s defined-at: requirements"); next }; pos = 4; print "row\t" cur "\t" $0; next }
  K == "system" && /^gate[ \t]*\|/ { n = split(trim($0), f, /[ \t]*\|[ \t]*/)
    if (n >= 4 && isid(f[2]) && f[3] ~ /^due / && isdate(trim(substr(f[3], 5)))) {
      if (n == 4 && f[4] == "open") { print "gate\t" f[2] "\t" trim(substr(f[3], 5)) "\topen\t-\t-"; next }
      if (n == 5 && f[4] ~ /^met / && isdate(trim(substr(f[4], 5))) && islink(f[5])) { print "gate\t" f[2] "\t" trim(substr(f[3], 5)) "\tmet\t" trim(substr(f[4], 5)) "\t" f[5]; next } }
    bad("not gate | <id> | due <date> | open, nor gate | <id> | due <date> | met <date> | <link>"); next }
  K == "outside" && /^steward:/ { v = trim(substr($0, 9)); if (ns++) bad("a second steward: line"); else if (!isid(v)) bad("steward: names no system"); else print "steward\t" v; next }
  K == "outside" && /^notice[ \t]*\|/ { n = split(trim($0), f, /[ \t]*\|[ \t]*/)
    if (n != 5 || !isdate(f[2]) || f[3] == "" || !isdate(f[4]) || !islink(f[5])) { bad("not notice | <date> | <what> | <effective date> | <link>"); next }
    print "notice\t" f[2] "\t" f[3] "\t" f[4] "\t" f[5]; next }
  K == "persons" && /^person[ \t]*\|/ { n = split(trim($0), f, /[ \t]*\|[ \t]*/)
    if (n != 3 || f[2] == "" || f[3] !~ /^uses:/) { bad("not person | <role> | uses: <system> <system>[ …]"); next }
    m = split(trim(substr(f[3], 6)), s, /[ \t]+/); ok = (m >= 1); for (i = 1; i <= m; i++) if (!isid(s[i])) ok = 0
    if (!ok) { bad("uses: names no system, or a word that is none"); next }; print "person\t" f[2] "\t" words(substr(f[3], 6)); next }
  K == "decision" { next }
  K == "index" && NR == 1 && $0 == "<!-- vid: written by hand -->" { print "index\t-\thand"; next }
  K == "index" && NR == 1 && $0 !~ /^<!-- vid: generated from [^ ]+ at [0-9a-f]+; do not edit -->$/ { bad("its first line is neither <!-- vid: generated from <system> at <commit>; do not edit --> nor <!-- vid: written by hand -->"); h1 = 1 }
  K == "index" && NR == 1 && !h1 { v = $0
    sub(/^<!-- vid: generated from /, "", v); s1 = v; sub(/ .*/, "", s1); c = v; sub(/^[^ ]+ at /, "", c); sub(/;.*/, "", c)
    if (!ishex(c)) { bad("its commit is not 40 hex"); next }; if (NM != "" && s1 != NM) { bad("it names " s1 ", not " NM); next }; print "index\t" s1 "\t" c; next }
  K == "index" && /^```vid-ecosystem[ \t]*$/ { if (ib) { bad("a second vid-ecosystem block"); ix = 1; next }; ib = 1; inb = 1; start = NR; next }
  K == "index" && /^```[ \t]*$/ { if (inb) blkend(start); inb = 0; ix = 0; next }
  K == "index" && (ix || /^[ \t]*$/) { next }
  K == "index" && inb { blk($0); if (OUT != "") print OUT; else bad(WHY); next }
  K == "index" && /^[ \t]*outside:/ { if (!ib) { bad("an outside: line before the block"); next }; need($0); if (OUT != "") print OUT; else bad(WHY); next }
  K == "index" && NR > 1 { bad("not a line of an index (the block, then the outside: lines)"); next }
  END { if (K == "interface" && inc) { vcbad(NR, "the vid-contract block is not closed"); vcclose(); ivc() }
    if (K == "decision") { if (NR == 0) printf "unread %s:1 — the decision is empty\n", P; else { d = P; sub(/^.*\//, "", d); sub(/\.md$/, "", d); print "decision\t" d } }
    if (K == "index") { if (NR == 0) printf "unread %s:1 — the index is empty\n", P; else if (!ib) printf "unread %s:%d — the index holds no vid-ecosystem block\n", P, NR
      else if (inb) { printf "unread %s:%d — the vid-ecosystem block is not closed\n", P, NR; blkend(start) } } }'; }
# contract_of <id> <v> <file> under|named: the vid-contract block of that version, verbatim, fences included, carriage returns
# removed — under: the first block after that version's line (an interface.md); named: the block whose interface: is <id> <v>.
# Non-zero, nothing printed, when there is none
contract_of() { tr -d '\r' < "$3" | awk -v I="$1" -v V="$2" -v H="$4" '
  !inc && /^v[0-9]+[ \t]*\|/ { cur = $0; sub(/[ \t]*\|.*/, "", cur) }
  !inc && /^```vid-contract[ \t]*$/ { inc = 1; n = 1; B[1] = $0; nm = ""; next }
  inc { B[++n] = $0
    if (nm == "" && $0 ~ /^interface:/) { nm = $0; sub(/^interface:[ \t]*/, "", nm); gsub(/[ \t]+/, " ", nm); sub(/ $/, "", nm) }
    if ($0 ~ /^```[ \t]*$/) { inc = 0; if ((H == "under" && cur == V) || (H == "named" && nm == I " " V)) { for (i = 1; i <= n; i++) print B[i]; f = 1; exit } } }
  END { exit !f }'; }
# formkind <hub path>: the form a hub path is, `<kind>` or `index <name>`; nothing for a path ViD reads no line of (EC-1)
formkind() { case $1 in
  ECOSYSTEM.md) echo persons ;;
  interfaces/*/interface.md) _x=${1#interfaces/}; _x=${_x%/interface.md}; case $_x in */*|'') ;; *) echo interface ;; esac ;;
  systems/*/system.md) _x=${1#systems/}; _x=${_x%/system.md}; case $_x in */*|'') ;; *) echo system ;; esac ;;
  systems/*/index.md) _x=${1#systems/}; _x=${_x%/index.md}; case $_x in */*|'') ;; *) echo "index $_x" ;; esac ;;
  outside/*.md) _x=${1#outside/}; case $_x in */*) ;; *) echo outside ;; esac ;;
  decisions/E-[0-9][0-9][0-9]*.md) _x=${1#decisions/E-}; case ${_x%.md} in *[!0-9]*) ;; *) echo decision ;; esac ;;
esac; }
# parse_path <hub path> <file>: the form at that path, parsed; non-zero for a path no form names
parse_path() { _k=$(formkind "$1"); [ -n "$_k" ] || return 1; case $_k in 'index '*) parse_form index "$2" "$1" "${_k#index }" ;; *) parse_form "$_k" "$2" "$1" ;; esac; }
# outsides: STAGES.md's outside: lines at the working tree, parsed (nothing without STAGES.md)
outsides() { [ ! -f STAGES.md ] || parse_outside STAGES.md STAGES.md; }
# stepstage <step>: the step's stage as the plan reads it. Ticket mode: checks/planner.sh steps, its third column. Develop, which keeps
# no ticket-mode file (EC-4.3): RUN-STATE's vid-plan block read by plan.sh's own parser (plan.sh parse <file>, its ranges expanded),
# the step's first row, and its stage as the planner gives a develop step its stage (stages.sh stage-of; a seam, stage 1)
stepstage() { if [ "$(ecomode)" = develop ]; then
    plan_block > "$W/steps"; [ -s "$W/steps" ] || die "RUN-STATE holds no vid-plan block under \"## The plan\""
    sh "$HERE/plan.sh" parse "$W/steps" > "$W/sparsed" 2> "$W/steps.e" || die "the plan does not hold (checks/plan.sh parse): $(sed -n 's/^ERR	//p' "$W/sparsed" | head -n 1)"
    grep -q "^step	$1	" "$W/sparsed" || die "no step $1 in the plan (RUN-STATE's vid-plan block)"
    _x=$(awk -F'\t' -v s="$1" '$1 == "row" && $3 == s { print $2; exit }' "$W/sparsed"); [ -n "$_x" ] || die "step $1 holds no row in the plan"
    case $_x in SEAM-*) echo 1 ;; *) sh "$HERE/stages.sh" stage-of "$_x" 2> "$W/steps.e" || die "the stage of $_x cannot be read (checks/stages.sh stage-of): $(head -n 1 "$W/steps.e")" ;; esac; return 0; fi
  sh "$HERE/planner.sh" steps > "$W/steps" 2> "$W/steps.e" || die "the plan's steps cannot be read (checks/planner.sh steps): $(head -n 1 "$W/steps.e")"
  awk -F'\t' -v s="$1" '$1 == s { print $3; f = 1; exit } END { exit !f }' "$W/steps" || die "no step $1 in the plan (sh checks/planner.sh steps)"; }
# met <main> <outside record>: whether that outside: line is met on the mirror at <main> (EC-4.2)
met() { [ -n "$1" ] || return 1; _k=$(printf '%s\n' "$2" | cut -f3); _a=$(printf '%s\n' "$2" | cut -f4); _b=$(printf '%s\n' "$2" | cut -f5)
  if [ "$_k" = version ]; then hubshow "$1" "interfaces/$_a/interface.md" > "$W/mf" 2>/dev/null || return 1
    parse_form interface "$W/mf" "interfaces/$_a/interface.md" | awk -F'\t' -v v="$_b" '$1 == "version" && $2 == v && $3 == "published" { f = 1 } END { exit !f }'
  else hubshow "$1" "systems/$_a/system.md" > "$W/mf" 2>/dev/null || return 1
    parse_form system "$W/mf" "systems/$_a/system.md" | awk -F'\t' -v g="$_b" '$1 == "gate" && $2 == g && $4 == "met" { f = 1 } END { exit !f }'; fi; }
# sig <commit>: the block, its fences with it, then `--`, then the vid-stages block's outside: lines, at that commit of the project
sig() { { git show "$1:ARCHITECTURE.md" 2>/dev/null | tr -d '\r' | awk '/^```vid-ecosystem[ \t]*$/ { b = 1; print; next } b { print } b && /^```[ \t]*$/ { exit }'
  echo '--'; git show "$1:STAGES.md" 2>/dev/null | tr -d '\r' | awk '/^```vid-stages[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { b = 0 } b && /^[ \t]*outside:/'; }; }

CMD=${1:-}; [ $# -eq 0 ] || shift
case $CMD in
  parse)   # the shared parsers (lane 0), read only
    case ${1:-} in
      block) F=${2:-ARCHITECTURE.md}; [ -f "$F" ] || die "no file $F"; parse_block "$F" "$F" ;;
      outside) F=${2:-STAGES.md}; [ -f "$F" ] || die "no file $F"; parse_outside "$F" "$F" ;;
      contract) [ $# -eq 4 ] || usage; I=$2; V=$3; S=$4; printf '%s\n' "$I" | grep -Eq '^[A-Za-z0-9][A-Za-z0-9._-]*$' || usage
        case $V in v[1-9]|v[1-9]*[0-9]) case ${V#v} in *[!0-9]*) usage ;; esac ;; *) usage ;; esac
        case $S in
          @*) C=${S#@}; case $C in ''|*[!0-9a-f]*) usage ;; esac
            C=$(hg rev-parse -q --verify "$C^{commit}" 2>/dev/null) || die "the mirror holds no commit ${S#@}"
            hubshow "$C" "interfaces/$I/interface.md" > "$W/cf" 2>/dev/null || exit 1; contract_of "$I" "$V" "$W/cf" under || exit 1 ;;
          *) [ -f "$S" ] || die "no file $S"
            case $(basename "$S") in interface.md) contract_of "$I" "$V" "$S" under || exit 1 ;; *) contract_of "$I" "$V" "$S" named || exit 1 ;; esac ;;
        esac ;;
      --all) M=${2:-$(hubmain)}; [ -n "$M" ] || die 'no hub main to read: the mirror holds none (no read yet, or no clone: in .vid/ecosystem)'
        hg cat-file -e "$M^{commit}" 2>/dev/null || die "the mirror holds no commit $M"
        hg ls-tree -r --name-only "$M" > "$W/ls" || die "the mirror's tree at $M cannot be read"
        while IFS= read -r p; do [ -n "$(formkind "$p")" ] || continue; hubshow "$M" "$p" > "$W/f" || continue
          parse_path "$p" "$W/f" | awk -v p="$p" '/^unread / { print; next } { print p "\t" $0 }'; done < "$W/ls" ;;
      ''|-*) usage ;;
      *) [ -n "$(formkind "$1")" ] || die "$1 is no form ViD reads (EC-1: interfaces/<id>/interface.md, systems/<name>/system.md, systems/<name>/index.md, outside/<name>.md, decisions/E-NNN.md, ECOSYSTEM.md)"
        if [ -n "${2:-}" ]; then [ -f "$2" ] || die "no file $2"; parse_path "$1" "$2"
        else M=$(hubmain); [ -n "$M" ] || die 'no hub main to read: the mirror holds none (no read yet, or no clone: in .vid/ecosystem)'
          hubshow "$M" "$1" > "$W/f" || die "the hub's main ($M) holds no $1"; parse_path "$1" "$W/f"; fi ;;
    esac; exit 0 ;;

  status)   # EC-4.2: the unmet outside: lines of a step's stage, offline
    case ${1:-} in --stage) N=${2:-}; case $N in ''|*[!0-9]*) usage ;; esac ;; ''|-*) usage ;; *) N=$(stepstage "$1") || exit 1 ;; esac
    outsides | awk -F'\t' -v n="$N" '$1 == "outside" && $2 == n' > "$W/need"; [ -s "$W/need" ] || exit 0
    M=$(hubmain); M12=$(printf '%s' "${M:-$(seenmain)}" | cut -c1-12); M12=${M12:-none}
    while IFS= read -r r; do met "$M" "$r" && continue
      case $(printf '%s\n' "$r" | cut -f3) in
        version) printf 'unmet %s %s not published (hub %s)\n' "$(printf '%s\n' "$r" | cut -f4)" "$(printf '%s\n' "$r" | cut -f5)" "$M12" ;;
        gate) printf 'unmet gate %s/%s not met (hub %s)\n' "$(printf '%s\n' "$r" | cut -f4)" "$(printf '%s\n' "$r" | cut -f5)" "$M12" ;;
      esac; done < "$W/need"; exit 0 ;;

  index)   # EC-1.3: systems/<name>/index.md, generated from HEAD
    [ $# -eq 0 ] || usage; git rev-parse -q --verify HEAD > /dev/null 2>&1 || die 'no commit at HEAD'
    git show HEAD:ARCHITECTURE.md > "$W/a" 2>/dev/null || die 'no ARCHITECTURE.md at HEAD'
    S=$(parse_block "$W/a" ARCHITECTURE.md | awk -F'\t' '$1 == "system" { print $2; exit }')
    grep -q '^```vid-ecosystem[[:space:]]*$' "$W/a" && [ -n "$S" ] || die 'no vid-ecosystem block naming its system at HEAD'
    sig HEAD > "$W/now"; C=''
    for c in $(git rev-list HEAD -- ARCHITECTURE.md STAGES.md); do sig "$c" > "$W/c"; if git rev-parse -q --verify "$c^" > /dev/null 2>&1; then sig "$c^" > "$W/p"; else : > "$W/p"; fi
      cmp -s "$W/c" "$W/p" || { C=$c; break; }; done
    [ -n "$C" ] || die 'no commit of HEAD changed the block'
    printf '<!-- vid: generated from %s at %s; do not edit -->\n' "$S" "$C"; sed '/^--$/d' "$W/now"; exit 0 ;;

  # ---- lane A: court check ----
  court)   # EC-2.2: the block's form alone, one file, offline; the staged ARCHITECTURE.md with no argument
    [ $# -le 1 ] || usage
    if [ -n "${1:-}" ]; then [ -f "$1" ] || die "no file $1"; F=$1; P=$1
    elif git rev-parse --git-dir > /dev/null 2>&1; then git show :ARCHITECTURE.md > "$W/court" 2> /dev/null || exit 0; F=$W/court; P=ARCHITECTURE.md
    else [ -f ARCHITECTURE.md ] || exit 0; F=ARCHITECTURE.md; P=ARCHITECTURE.md; fi
    parse_block "$F" "$P" | sed -n 's/^unread /ECOSYSTEM  /p' > "$W/bad"; [ -s "$W/bad" ] || exit 0
    echo "ViD ecosystem: rejected — $P's vid-ecosystem or vid-contract block does not hold (EC-2.2):" >&2; cat "$W/bad"; exit 1 ;;
  check)   # EC-5.2: a candidate folder's versions against the pins on the hub's main and in the folder; its lines of the forms
    [ $# -eq 1 ] || usage; C=$1; [ -d "$C" ] || die "no folder $C"
    M=$(hubmain); : > "$W/out"; : > "$W/pins"
    pins() { awk -F'\t' -v p="$1" '$1 == "consumes" { print $2 "\t" $3 "\t" p }'; }
    ( cd "$C" && find . -type f ! -path './.git/*' | sed 's#^\./##' | LC_ALL=C sort ) > "$W/paths"
    while IFS= read -r p; do k=$(formkind "$p"); [ -n "$k" ] || continue; parse_path "$p" "$C/$p" > "$W/rec" || continue
      grep '^unread ' "$W/rec" >> "$W/out" || :; case $k in 'index '*) pins "$p" < "$W/rec" >> "$W/pins" ;; esac; done < "$W/paths"
    if [ -n "$M" ]; then hg ls-tree -r --name-only "$M" -- systems > "$W/ls" 2> /dev/null || : > "$W/ls"
      while IFS= read -r p; do case $(formkind "$p") in 'index '*) ;; *) continue ;; esac
        hubshow "$M" "$p" > "$W/f" || continue; parse_path "$p" "$W/f" | pins "$p" >> "$W/pins"; done < "$W/ls"; fi
    grep '^interfaces/[^/]*/interface\.md$' "$W/paths" | while IFS= read -r p; do i=${p#interfaces/}; i=${i%/interface.md}
      parse_path "$p" "$C/$p" | awk -F'\t' '$1 == "version"' > "$W/new"
      tr -d '\r' < "$C/$p" | sed -n 's/^\(v[0-9][0-9]*\)[[:space:]]*|.*/\1/p' > "$W/raw"
      : > "$W/old"; if [ -n "$M" ] && hubshow "$M" "$p" > "$W/f"; then parse_path "$p" "$W/f" | awk -F'\t' '$1 == "version"' > "$W/old"; fi
      awk -F'\t' -v id="$i" -v NEW="$W/new" -v RAW="$W/raw" -v OLD="$W/old" '
        FNR == NR { if ($1 == id) PB[$2] = PB[$2] (index(" " PB[$2] " ", " " $3 " ") ? "" : (PB[$2] == "" ? "" : " ") $3); next }
        END { while ((getline l < RAW) > 0) RW[l] = 1
          while ((getline l < NEW) > 0) { split(l, a, "\t"); NS[a[2]] = a[3]; NU[a[2]] = a[6]; NO[++n] = a[2] }
          while ((getline l < OLD) > 0) { split(l, a, "\t"); v = a[2]; OS[v] = a[3]; if (!(v in PB)) continue; w = " — pinned by " PB[v]
            if (!(v in NS)) { if (!(v in RW)) print "remove " id " " v w; continue }
            if (NS[v] == "retired" && a[3] != "retired") { print "retire " id " " v w; continue }
            if (a[3] == "published" && NS[v] == "published" && NU[v] != "-" && (a[6] == "-" || NU[v] < a[6])) print "served-until " id " " v " " (a[6] == "-" ? "none" : a[6]) " -> " NU[v] w }
          for (k = 1; k <= n; k++) { v = NO[k]; if (NS[v] == "retired" && !(v in OS) && (v in PB)) print "retire " id " " v " — pinned by " PB[v] } }' "$W/pins" >> "$W/out"
      # a published example is kept: each version published on main that the folder still holds and does not retire keeps
      # every example of main's block for it, word for word; an added example, a drafted or a new version are free
      [ -n "$M" ] && hubshow "$M" "$p" > "$W/kf" 2> /dev/null || continue
      awk -F'\t' '$3 == "published" { print $2 }' "$W/old" | while IFS= read -r v; do
        awk -F'\t' -v v="$v" '$2 == v && $3 != "retired" { f = 1 } END { exit !f }' "$W/new" || continue
        contract_of "$i" "$v" "$W/kf" under > "$W/ko" || continue
        contract_of "$i" "$v" "$C/$p" under > "$W/kn" || : > "$W/kn"
        awk -v id="$i" -v v="$v" 'FNR == 1 { k++ } /^```/ { x = ""; next } /^[ \t]*$/ { next }
          /^[ \t]/ { if (x != "") T[k, x] = T[k, x] "\n" $0; next }
          /^example[ \t]/ { x = $0; sub(/^example[ \t]+/, "", x); sub(/[ \t]*\|.*/, "", x); if (k == 1) O[++n] = x; T[k, x] = $0; next }
          { x = "" }
          END { for (j = 1; j <= n; j++) { e = O[j]; w = !((2, e) in T) ? "removed" : (T[2, e] != T[1, e] ? "changed" : "")
              if (w != "") print "example " id " " v " " e " " w " — a published example is kept; a changed promise is a new version" } }' "$W/ko" "$W/kn"
      done >> "$W/out"; done
    # the rows in force: each interface a provides: line of the block names, each of its versions whose defined-at commit the
    # project holds — every row (as the form reads it) the row in force of its id at that commit, word for word, and every
    # defined-at id with a row
    : > "$W/blk"; [ ! -f ARCHITECTURE.md ] || parse_block ARCHITECTURE.md ARCHITECTURE.md > "$W/blk"
    awk -F'\t' '$1 == "provides" && !s[$2]++ { print $2 }' "$W/blk" | while IFS= read -r i; do p=interfaces/$i/interface.md
      [ -f "$C/$p" ] || continue; parse_path "$p" "$C/$p" > "$W/ir" || continue
      awk -F'\t' '$1 == "defined-at" { print $2 "\t" $3 "\t" $4 }' "$W/ir" | while IFS='	' read -r v c ids; do
        git cat-file -e "$c^{commit}" 2> /dev/null || continue; inforce "$c" > "$W/eff"
        awk -F'\t' -v v="$v" -v c12="$(printf %.12s "$c")" -v ids="$ids" -v EFF="$W/eff" '
          BEGIN { while ((getline l < EFF) > 0) { k = l; sub(/[ \t]*\|.*/, "", k); R[k] = l } }
          $1 == "row" && $2 == v { r = substr($0, length($1 $2) + 3); k = r; sub(/[ \t]*\|.*/, "", k); H[k] = 1
            if (!(k in R) || r != R[k]) print "row " k " " v " — not the row in force at " c12 }
          END { n = split(ids, a, " "); for (j = 1; j <= n; j++) if (!(a[j] in H)) print "row " a[j] " " v " — missing" }' "$W/ir"
      done; done | awk '!s[$0]++' >> "$W/out"
    [ -s "$W/out" ] || exit 0; cat "$W/out"; exit 1 ;;

  # ---- lane B1: read judged baseline ----
  read|judged|baseline)   # EC-3: the one reading of the hub, the session's verdicts on what moved, join's baseline (EC-9.2)
    # hlog <kind> <field>…: one record appended to .vid/hub/log, tab-separated, the UTC time first
    hlog() { mkdir -p .vid/hub || die '.vid/hub could not be made'; _l=$(stamp); for _f; do _l="$_l	$_f"; done
      printf '%s\n' "$_l" >> .vid/hub/log || die '.vid/hub/log could not be written'; }
    # hrec <kind>: the log's records of that kind, the time and the kind taken off
    hrec() { awk -F'\t' -v k="$1" '$2 == k { s = $3; for (i = 4; i <= NF; i++) s = s "\t" $i; print s }' .vid/hub/log 2>/dev/null || true; }
    # isjudged <main>: the baseline or a judged record names that main
    isjudged() { awk -F'\t' -v m="$1" '($2 == "baseline" || $2 == "judged") && $3 == m { f = 1 } END { exit !f }' .vid/hub/log 2>/dev/null; }
    # lastj: the last judged commit, the main of the newest baseline or judged record; nothing when none
    lastj() { awk -F'\t' '$2 == "baseline" || $2 == "judged" { m = $3 } END { if (m != "") print m }' .vid/hub/log 2>/dev/null || true; }
    # pendings: each pending record standing (no answered or drop of its main and path since), `<main> TAB <path>`, in order
    pendings() { awk -F'\t' '$2 == "pending" { k = $3 "\t" $4; if (!(k in S)) { n++; O[n] = k }; P[k] = 1; S[k] = 1 }
      $2 == "answered" || $2 == "drop" { delete P[$3 "\t" $4] } END { for (i = 1; i <= n; i++) if (O[i] in P) print O[i] }' .vid/hub/log 2>/dev/null || true; }
    # prjudged <n> <head>: this system judged that pull request at that head (a judged-pr record)
    prjudged() { awk -F'\t' -v n="$1" -v h="$2" '$2 == "judged-pr" && $3 == n && $4 == h { f = 1 } END { exit !f }' .vid/hub/log 2>/dev/null; }
    # held <commit>: the mirror holds it
    held() { [ -n "$1" ] && hg cat-file -e "$1^{commit}" 2>/dev/null; }
    # changes <from> <to> <label>: `file <status> <path>` a line for each file changed, pages/ left out, into $W/fl; the
    # difference into $W/df, under `== diff <label>`
    changes() { hg diff-tree -r --no-renames --name-status "$1" "$2" 2> /dev/null | awk -F'\t' '$2 !~ /^pages\// { print "file\t" $1 "\t" $2 }' > "$W/fl"
      _ps=$(cut -f3 "$W/fl"); [ -z "$_ps" ] || { echo "== diff $3"; hg diff-tree -r -p --no-renames --no-color "$1" "$2" -- $_ps; } >> "$W/df"; }
    # mainline <main>: the hub's main ViD's read is at: develop, the clone's main; else one listing GET and the main fetched
    mainline() { if [ "$(ecomode)" = develop ]; then _c=$(clonedir); [ -n "$_c" ] || die "develop reads the hub from the owner's clone: name it in .vid/ecosystem (clone: <path>)"
        hg rev-parse -q --verify 'refs/heads/main^{commit}' 2>/dev/null || die "the clone $_c holds no main: clone the hub there, then refresh it"
      else sh "$HERE/github.sh" hub-list --main > "$W/l1" 2> "$W/e" || { cat "$W/e" >&2; die "the hub's main could not be read (github.sh hub-list --main, its words above)"; }
        _m=$(awk -F'\t' '$1 == "main" { print $2; exit }' "$W/l1"); held "$_m" || sh "$HERE/github.sh" hub-fetch > /dev/null 2> "$W/e" || { cat "$W/e" >&2; die 'the hub could not be fetched into .vid/hub.git (github.sh hub-fetch, its words above)'; }
        held "$_m" || die "the hub's main $_m is not in .vid/hub.git after the fetch: the hub moved meanwhile; run it again"; printf '%s\n' "$_m"; fi; }
    HB=$(hubname)
    case $CMD in
      read)   # EC-3.2, 3.3, 3.6
        [ $# -eq 0 ] || usage
        if [ -z "$HB" ]; then [ ! -f ARCHITECTURE.md ] || parse_block ARCHITECTURE.md ARCHITECTURE.md | grep '^unread ' || true; exit 0; fi
        MODE=$(ecomode); mkdir -p .vid/hub .vid/round || die '.vid/hub or .vid/round could not be made'
        if [ "$MODE" = develop ]; then M=$(mainline) || exit 1; printf 'main\t%s\n' "$M" > "$W/list"   # the clone: no network call, no pull requests
        else sh "$HERE/github.sh" hub-list > "$W/list" 2> "$W/e" || { cat "$W/e" >&2; die 'the hub could not be listed (github.sh hub-list, its words above)'; }
          M=$(awk -F'\t' '$1 == "main" { print $2; exit }' "$W/list"); fi
        # EC-3.2: quiet when the listing equals what was seen and the mirror holds every commit of it
        Q=''; if cmp -s "$W/list" .vid/hub/seen; then Q=1; for c in $(awk -F'\t' '$1 == "main" { print $2 } $1 == "pr" { print $3 }' "$W/list"); do held "$c" || { Q=''; break; }; done; fi
        [ -n "$(hrec baseline)" ] || { hlog baseline "$M"; BL=$M; }   # EC-3.3: joined by hand, no baseline at all — this read's main
        if [ -z "$Q" ]; then   # EC-3.3: something moved — fetched, then what moved written to .vid/round/hub
          if [ "$MODE" != develop ]; then
            sh "$HERE/github.sh" hub-fetch $(awk -F'\t' '$1 == "pr" { print $2 }' "$W/list") > /dev/null 2> "$W/e" || { cat "$W/e" >&2; die 'the hub could not be fetched into .vid/hub.git (github.sh hub-fetch, its words above)'; }
            for c in $(awk -F'\t' '$1 == "main" { print $2 } $1 == "pr" { print $3 }' "$W/list"); do held "$c" || die "$c, listed, is not in .vid/hub.git after the fetch: the hub moved meanwhile; read again"; done; fi
          put .vid/hub/seen < "$W/list" || die '.vid/hub/seen could not be written'
          LJ=$(lastj); : > "$W/df"
          { echo "# .vid/round/hub — what moved on the hub since the last judged commit, written by ecosystem.sh read (EC-3.3); read by the session,"
            echo "# which records its verdicts with ecosystem.sh judged and judged-pr. Tab lines: \`hub <owner/repo> <UTC>\`; \`main <last judged> <main>\`"
            echo "# and a \`file <A|M|D> <path>\` line per file changed on main since; \`pr <n> <head> <base>\` and its \`file\` lines (its head against"
            echo "# its base) for each open pull request whose head is not judged; the pages folder left out. Then each difference, under \`== diff main\` or"
            echo "# \`== diff pr <n>\`, as git gives it."
            printf 'hub\t%s\t%s\n' "$HB" "$(stamp)"
            if [ -n "$LJ" ] && [ "$LJ" != "$M" ]; then printf 'main\t%s\t%s\n' "$LJ" "$M"
              if held "$LJ"; then changes "$LJ" "$M" main; cat "$W/fl"
              else echo "# the last judged commit $LJ is not in the mirror: every file of main is listed"
                hg ls-tree -r --name-only "$M" | awk '$0 !~ /^pages\// { print "file\tA\t" $0 }'; fi; fi
            awk -F'\t' '$1 == "pr"' "$W/list" > "$W/prs"
            while IFS='	' read -r _ n h b; do prjudged "$n" "$h" && continue; printf 'pr\t%s\t%s\t%s\n' "$n" "$h" "$b"
              held "$b" || b=$M; mb=$(hg merge-base "$b" "$h" 2>/dev/null) || mb=$b; changes "$mb" "$h" "pr $n"; cat "$W/fl"; done < "$W/prs"
            cat "$W/df"; } > "$W/rh"
          put .vid/round/hub < "$W/rh" || die '.vid/round/hub could not be written'; fi
        # the lines: the baseline taken, the main and each proposal not judged, then the standing lines (EC-3.6)
        [ -z "${BL:-}" ] || printf 'hub-baseline %s\n' "$(printf %.12s "$BL")"
        isjudged "$M" || printf 'hub-changed %s\n' "$M"
        awk -F'\t' '$1 == "pr" { print $2 "\t" $3 }' "$W/list" | while IFS='	' read -r n h; do prjudged "$n" "$h" || printf 'hub-proposal #%s %s\n' "$n" "$(printf %.12s "$h")"; done
        pendings | awk -F'\t' '{ print "hub-pending " substr($1, 1, 12) " " $2 }'
        : > "$W/blk"; [ ! -f ARCHITECTURE.md ] || parse_block ARCHITECTURE.md ARCHITECTURE.md > "$W/blk"
        : > "$W/out"; [ ! -f STAGES.md ] || parse_outside STAGES.md STAGES.md > "$W/out"
        # eco-due: a version a pin names retired, or served until at most 30 days from today
        TD=$(( $(date -u +%s) / 86400 ))
        awk -F'\t' '$1 == "consumes" && !s[$2 "\t" $3]++ { print $2 "\t" $3 }' "$W/blk" | while IFS='	' read -r i v; do
          hubshow "$M" "interfaces/$i/interface.md" > "$W/if" 2>/dev/null || continue
          parse_form interface "$W/if" "interfaces/$i/interface.md" | awk -F'\t' -v v="$v" -v i="$i" -v td="$TD" '
            function dn(s,   y, m, d, e, yy, dy) { y = substr(s, 1, 4) + 0; m = substr(s, 6, 2) + 0; d = substr(s, 9, 2) + 0; if (m <= 2) y--; e = int(y / 400); yy = y - e * 400
              dy = int((153 * (m > 2 ? m - 3 : m + 9) + 2) / 5) + d - 1; return e * 146097 + yy * 365 + int(yy / 4) - int(yy / 100) + dy - 719468 }
            $1 == "version" && $2 == v { if ($3 == "retired") print "eco-due " i " " v " " $4; else if ($3 == "published" && $6 != "-" && dn($6) - td <= 30) print "eco-due " i " " v " " $6; exit }'; done
        # eco-index: this system's index on the hub's main differs from the one generated now
        S=$(awk -F'\t' '$1 == "system" { print $2; exit }' "$W/blk")
        if [ -n "$S" ] && sh "$0" index > "$W/ix" 2> /dev/null; then hubshow "$M" "systems/$S/index.md" > "$W/hx" 2> /dev/null || : > "$W/hx"
          cmp -s "$W/ix" "$W/hx" || echo eco-index; fi
        # eco-provides: a REQ row a provides: line names differs between its version's defined-at commit and HEAD (local git)
        rows() { inforce "$1" | awk -F'|' -v id="$2" '{ a = $1; gsub(/^[ \t]+|[ \t]+$/, "", a); if (a == id) print }'; }
        # its other reasons, each with its why: this system's contract block against the hub's copy on main; no block at all
        HD=''; ! git rev-parse -q --verify 'HEAD^{commit}' > /dev/null 2>&1 || HD=1
        awk -F'\t' '$1 == "provides" { print $2 "\t" $3 "\t" $4 }' "$W/blk" | while IFS='	' read -r i v rq; do
          if [ -n "$HD" ]; then
            C=''; ! hubshow "$M" "interfaces/$i/interface.md" > "$W/pf" 2>/dev/null ||
              C=$(parse_form interface "$W/pf" "interfaces/$i/interface.md" | awk -F'\t' -v v="$v" '$1 == "defined-at" && $2 == v { print $3; exit }')
            d=''; if [ -z "$C" ] || ! git cat-file -e "$C^{commit}" 2> /dev/null; then d=1
            else for r in $(printf '%s\n' "$rq" | tr ' ' '\n'); do rows "$C" "$r" > "$W/r0"; rows HEAD "$r" > "$W/r1"; cmp -s "$W/r0" "$W/r1" || { d=1; break; }; done; fi
            [ -z "$d" ] || printf 'eco-provides %s %s\n' "$i" "$v"; fi
          if ! contract_of "$i" "$v" ARCHITECTURE.md named > "$W/pb"; then printf 'eco-provides %s %s no vid-contract block in ARCHITECTURE.md\n' "$i" "$v"
          else : > "$W/ph"; ! hubshow "$M" "interfaces/$i/interface.md" > "$W/pf" 2>/dev/null || contract_of "$i" "$v" "$W/pf" under > "$W/ph" || : > "$W/ph"
            [ -s "$W/ph" ] && cmp -s "$W/pb" "$W/ph" || printf "eco-provides %s %s its contract block differs from the hub's copy at %.12s\n" "$i" "$v" "$M"; fi; done
        # a version the hub serves for this system (published, in an interface whose provider: it is) that no provides: line names
        if [ -n "$S" ]; then hg ls-tree -r --name-only "$M" -- interfaces 2> /dev/null | grep '^interfaces/[^/]*/interface\.md$' | while IFS= read -r p; do
            i=${p#interfaces/}; i=${i%/interface.md}; hubshow "$M" "$p" > "$W/sf" 2> /dev/null || continue
            parse_form interface "$W/sf" "$p" | awk -F'\t' -v i="$i" -v S="$S" -v BLK="$W/blk" '
              BEGIN { while ((getline l < BLK) > 0) { split(l, a, "\t"); if (a[1] == "provides") PV[a[2] " " a[3]] = 1 } }
              $1 == "provider" { pr = $2 } $1 == "version" && $3 == "published" { V[++n] = $2 }
              END { if (pr != S) exit; for (k = 1; k <= n; k++) if (!((i " " V[k]) in PV)) print "eco-provides " i " " V[k] " the hub serves it for " S "; no provides: line names it" }'; done; fi
        # eco-seam (EC-2.4): every via names a seam row whose purpose names its pin; every outside: line's version is pinned
        : > "$W/sr"; [ ! -f INVENTORY.md ] || tr -d '\r' < INVENTORY.md | awk -F'|' '/^```vid-inventory/ { b = 1; next } b && /^```/ { b = 0 }
          b { k = $1; gsub(/^[ \t]+|[ \t]+$/, "", k); if (k != "seam") next; i = $2; p = $4; gsub(/^[ \t]+|[ \t]+$/, "", i); gsub(/^[ \t]+|[ \t]+$/, "", p)
              pe = "-"; for (f = 5; f <= NF; f++) { x = $f; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x ~ /^peer:/) { pe = x; sub(/^peer:[ \t]*/, "", pe) } }; print i "\t" p "\t" pe }' > "$W/sr"
        awk -F'\t' -v SR="$W/sr" -v OF="$W/out" '
          function names(p, t,   i, a, b, r) { r = p; while ((i = index(r, t)) > 0) { a = (i == 1) ? "" : substr(r, i - 1, 1); b = substr(r, i + length(t), 1)
              if (a !~ /[A-Za-z0-9_\/-]/ && b !~ /[A-Za-z0-9_-]/) return 1; r = substr(r, i + 1) }; return 0 }
          function via(t, s,   n, x, k) { n = split(s, x, " "); for (k = 1; k <= n; k++) { if (!(x[k] in P)) print "eco-seam " x[k] " no seam row of INVENTORY.md has this id (the via of " t ")"
              else if (!names(P[x[k]], t)) print "eco-seam " x[k] " its purpose does not name " t " (the via of " t ")" } }
          BEGIN { while ((getline l < SR) > 0) { split(l, a, "\t"); P[a[1]] = a[2] } }
          FILENAME != OF && $1 == "consumes" { via($2 " " $3, $6); V[$2 " " $3] = 1 } FILENAME != OF && $1 == "consumes-outside" { via("outside/" $2, $3) }
          FILENAME == OF && $1 == "outside" && $3 == "version" && !(($4 " " $5) in V) { print "eco-seam STAGE-" $2 " outside: needs " $4 " " $5 ", a version no consumes: line pins" }' "$W/blk" "$W/out"
        # the contract copy: per pin, keyed by its first via seam, this system's copy of the pinned version's block against the
        # hub's block at the pin's commit (when the mirror holds it); no block on either side, no line
        awk -F'\t' '$1 == "consumes" { print $2 "\t" $3 "\t" $6 "\t" $7 }' "$W/blk" | while IFS='	' read -r i v sm lk; do
          c=$(printf '%s\n' "$lk" | sed -n 's#^https://github\.com/[^/]*/[^/]*/blob/\([0-9a-f]\{40\}\)/.*#\1#p'); k=${sm%% *}
          [ -n "$c" ] && hg cat-file -e "$c^{commit}" 2> /dev/null || continue
          : > "$W/ch"; ! hubshow "$c" "interfaces/$i/interface.md" > "$W/cf" 2> /dev/null || contract_of "$i" "$v" "$W/cf" under > "$W/ch" || : > "$W/ch"
          if contract_of "$i" "$v" ARCHITECTURE.md named > "$W/cl"; then
            [ -s "$W/ch" ] && cmp -s "$W/cl" "$W/ch" || printf 'eco-seam %s contract copy of %s %s differs from the hub at %.12s\n' "$k" "$i" "$v" "$c"
          elif [ -s "$W/ch" ]; then printf 'eco-seam %s contract copy of %s %s is missing; the hub at %.12s holds one\n' "$k" "$i" "$v" "$c"; fi
        done | awk '!s[$0]++'
        # the peers, in a member system (one whose ARCHITECTURE.md holds the block): each seam row names the member or outside
        # it reaches; members are the systems/<name>/ folders holding a system.md or an index.md, and every interface's provider
        if [ -n "$S" ]; then hg ls-tree -r --name-only "$M" -- systems interfaces > "$W/ml" 2> /dev/null || : > "$W/ml"
          awk -F/ 'NF == 3 && $1 == "systems" && ($3 == "system.md" || $3 == "index.md") { print "member\t" $2 }' "$W/ml" > "$W/mem"
          grep '^interfaces/[^/]*/interface\.md$' "$W/ml" | while IFS= read -r p; do i=${p#interfaces/}; i=${i%/interface.md}
            hubshow "$M" "$p" > "$W/mf2" 2> /dev/null || continue; parse_form interface "$W/mf2" "$p" | awk -F'\t' -v i="$i" '$1 == "provider" { print "member\t" $2; print "provider\t" i "\t" $2; exit }'; done >> "$W/mem"
          awk -F'\t' -v MEM="$W/mem" -v BLK="$W/blk" '
            function names(p, t,   i, a, b, r) { r = p; while ((i = index(r, t)) > 0) { a = (i == 1) ? "" : substr(r, i - 1, 1); b = substr(r, i + length(t), 1)
                if (a !~ /[A-Za-z0-9_\/-]/ && b !~ /[A-Za-z0-9_-]/) return 1; r = substr(r, i + 1) }; return 0 }
            BEGIN { while ((getline l < MEM) > 0) { split(l, a, "\t"); if (a[1] == "member") MB[a[2]] = 1; else PV[a[2]] = a[3] }
              while ((getline l < BLK) > 0) { n = split(l, a, "\t")
                if (a[1] == "provides") OWN[a[2] " " a[3]] = 1
                if (a[1] == "consumes") { m = split(a[6], x, " "); for (k = 1; k <= m; k++) { VI[x[k]] = VI[x[k]] " " a[2]; if (a[2] in PV) NAMED[x[k], PV[a[2]]] = 1 } }
                if (a[1] == "consumes-outside") { m = split(a[3], x, " "); for (k = 1; k <= m; k++) VO[x[k]] = VO[x[k]] " " a[2] } } }
            { id = $1; pe = $3
              if (pe == "-") { print "eco-seam " id " names no peer:"; next }
              if (pe != "outside" && !(pe in MB)) print "eco-seam " id " peer: " pe " is neither a member nor outside"
              if (pe in MB && !((id, pe) in NAMED)) { own = 0; for (o in OWN) if (names($2, o)) own = 1
                if (!own) print "eco-seam " id " reaches member " pe "; no pin of its interfaces names it" }
              m = split(VI[id], x, " "); for (k = 1; k <= m; k++) if ((x[k] in PV) && PV[x[k]] != pe && !SA[id, x[k]]++) print "eco-seam " id " its peer is " pe ", but " x[k] " is provided by " PV[x[k]]
              m = split(VO[id], x, " "); for (k = 1; k <= m; k++) if (pe != "outside" && !SO[id, x[k]]++) print "eco-seam " id " its peer is " pe ", but outside/" x[k] " is an outside system" }' "$W/sr"; fi
        # unread: a line of the block, of the outside: lines or of a hub form at the main that does not parse (EC-1)
        { grep -h '^unread ' "$W/blk" "$W/out" || true; sh "$0" parse --all "$M" 2> /dev/null | grep '^unread ' || true; } | awk '!s[$0]++'
        exit 0 ;;

      judged)   # EC-3.4: judged <main> [--pending <path> …] [--answered <path>] [--drop <path> "<words>"]
        [ $# -ge 1 ] || usage; [ -n "$HB" ] || die "no hub is named: the vid-ecosystem block's ecosystem:, or .vid/ecosystem's hub:"
        case $1 in *[!0-9a-f]*|'') usage ;; esac; [ ${#1} -ge 7 ] || usage
        M=$(hg rev-parse -q --verify "$1^{commit}" 2> /dev/null) || die "$1 is no commit the mirror holds (ecosystem.sh read fetches the hub's main)"; shift
        pendings > "$W/pd"; : > "$W/ops"
        while [ $# -gt 0 ]; do case $1 in
          --pending) [ $# -ge 2 ] && [ -n "$2" ] || usage; p=$2; shift 2
            case $p in /*|*..*) die "$p: name a path of the hub from its top" ;; esac
            if [ "$(hg cat-file -t "$M:$p" 2> /dev/null)" = blob ]; then C=$M
            else D=$(hg log -1 --first-parent -m --diff-filter=D --format=%H "$M" -- "$p" 2> /dev/null); [ -n "$D" ] || die "$p is no file of the hub's main at $(printf %.12s "$M"), nor one its history deleted"
              C=$(hg rev-parse -q --verify "$D^1" 2> /dev/null) && [ "$(hg cat-file -t "$C:$p" 2> /dev/null)" = blob ] || die "$p, deleted by $(printf %.12s "$D"), is not held at that commit's first parent"; fi
            printf 'pending\t%s\t%s\n' "$p" "$C" >> "$W/ops" ;;
          --answered) [ $# -ge 2 ] && [ -n "$2" ] || usage; grep -qxF "$M	$2" "$W/pd" || die "no hub-pending $(printf %.12s "$M") $2 stands: nothing answered"
            printf 'answered\t%s\n' "$2" >> "$W/ops"; shift 2 ;;
          --drop) [ $# -ge 3 ] && [ -n "$2" ] || usage; w=$(printf '%s' "$3" | tr '\t\n\r' '   ' | sed 's/^ *//;s/ *$//'); [ -n "$w" ] || die "--drop takes the owner's words for leaving $2"
            grep -qxF "$M	$2" "$W/pd" || die "no hub-pending $(printf %.12s "$M") $2 stands: nothing dropped"
            printf 'drop\t%s\t%s\n' "$2" "$w" >> "$W/ops"; shift 3 ;;
          *) usage ;; esac; done
        if isjudged "$M"; then echo "ViD ecosystem: $(printf %.12s "$M") is judged already"; else hlog judged "$M"; echo "ViD ecosystem: judged $(printf %.12s "$M")"; fi
        while IFS='	' read -r k p x; do case $k in
          pending) if grep -qxF "$M	$p" "$W/pd"; then echo "ViD ecosystem: $p stands pending already"; else hlog pending "$M" "$p" "$x"; printf '%s\n' "$M	$p" >> "$W/pd"
              echo "ViD ecosystem: hub-pending $(printf %.12s "$M") $p — its cite https://github.com/$HB/blob/$x/$p"; fi ;;
          answered) hlog answered "$M" "$p"; echo "ViD ecosystem: $p answered" ;;
          drop) hlog drop "$M" "$p" "$x"; echo "ViD ecosystem: $p dropped, in the owner's words" ;;
        esac; done < "$W/ops"; exit 0 ;;

      baseline)   # EC-9.2: join's record of the hub's main it read, the first judged commit
        [ $# -eq 0 ] || usage; [ -n "$HB" ] || die "no hub is named: the vid-ecosystem block's ecosystem:, or .vid/ecosystem's hub:"
        B=$(hrec baseline | tail -n 1); [ -z "$B" ] || { echo "ViD ecosystem: the baseline stands, $(printf %.12s "$B")"; exit 0; }
        M=$(mainline) || exit 1; hlog baseline "$M"; echo "ViD ecosystem: baseline $(printf %.12s "$M") recorded, the hub's main this system joined at"; exit 0 ;;
    esac ;;

  # ---- lane C1: judged-pr impact lay ----
  judged-pr|impact|lay)   # EC-3.4, EC-6.4, EC-7 (lane C1)
    # c1me: the block's system:, nothing when there is no block (the ecosystem folder)
    c1me() { [ ! -f ARCHITECTURE.md ] || parse_block ARCHITECTURE.md ARCHITECTURE.md | awk -F'\t' '$1 == "system" { print $2; exit }'; }
    # c1log <field> …: one line appended to .vid/hub/log, the UTC time first, the fields tab-separated
    c1log() { mkdir -p .vid/hub || die '.vid/hub could not be made'
      { stamp | tr -d '\n'; for _f; do printf '\t%s' "$(printf '%s' "$_f" | tr '\t\r\n' '   ')"; done; echo; } >> .vid/hub/log || die '.vid/hub/log could not be written'; }
    # c1verd <n> <head>: this system's newest recorded verdict on that pull request at that head, `<fine|breaks> TAB <why> TAB <posted|unposted>`
    c1verd() { awk -F'\t' -v n="$1" -v h="$2" '$2 == "judged-pr" && $3 == n && $4 == h { v = $5 "\t" $6; p = "unposted" } $2 == "posted" && $3 == n && $4 == h && v != "" { p = "posted" } END { if (v != "") print v "\t" p }' .vid/hub/log 2>/dev/null; }
    # c1body <system> <head> <fine|breaks> <why>: the verdict's comment, EC-7.3.2's form
    c1body() { if [ "$3" = fine ]; then printf 'ViD %s at %s: fine\n' "$1" "$(printf '%s' "$2" | cut -c1-12)"; else printf 'ViD %s at %s: breaks %s\n' "$1" "$(printf '%s' "$2" | cut -c1-12)" "$4"; fi; }
    # c1post <n> <head> <fine|breaks> <why>: the verdict posted on the hub's pull request (github.sh hub-comment), then `posted` recorded
    c1post() { c1body "$ME" "$2" "$3" "$4" > "$W/vb"; sh "$HERE/github.sh" hub-comment "$1" --body-file "$W/vb" > /dev/null 2> "$W/e" ||
        die "the verdict is recorded, not posted on #$1: $(head -n 1 "$W/e") — sh checks/ecosystem.sh impact #$1 post posts it"
      c1log posted "$1" "$2"; echo "ViD ecosystem: posted on #$1: $(cat "$W/vb")"; }
    # c1base: the hub's main a payload is read against — develop: the clone's main; the GitHub modes: .vid/hub.git's refs/hub/main
    # (the main as last fetched; eco-propose fetches it just before), else the seen main
    c1base() { if [ "$(ecomode)" != develop ] || [ "${ECOMIRROR:-}" = fetched ]; then git --git-dir=.vid/hub.git rev-parse -q --verify 'refs/hub/main^{commit}' 2>/dev/null && return 0; fi; hubmain; }
    # c1cand <folder>: a candidate folder (EC-6.2), its files' hub paths into $W/cf, the folder's absolute path in CF; refused: no
    # folder, no file, a link or a path of other characters, pages/ (ViD makes the page), an interface's changes/ (its team's engineer's, EC-10.2)
    c1cand() { [ -d "$1" ] || die "no candidate folder $1"; CF=$(cd "$1" && pwd -P) || die "the candidate folder $1 cannot be read"
      [ -z "$(find "$CF" ! -type d ! -type f | head -n 1)" ] || die "the candidate folder holds a link or a special file: $(find "$CF" ! -type d ! -type f | head -n 1)"
      (cd "$CF" && find . -type f) | sed 's#^\./##' | LC_ALL=C sort > "$W/cf"; [ -s "$W/cf" ] || die "the candidate folder $1 holds no file"
      while IFS= read -r _p; do printf '%s\n' "$_p" | grep -qE '^[A-Za-z0-9_-][A-Za-z0-9._-]*(/[A-Za-z0-9_-][A-Za-z0-9._-]*)*$' || die "$_p is no hub path ViD writes (letters, digits, . _ - and /, no part opening with a dot)"
        case $_p in pages/*) die "$_p: pages/ is ViD's own, the page eco-propose and lay make" ;;
          interfaces/*/changes/*) die "$_p: an interface's changes/<release>.md is its team's engineer's, put in the pull request by hand, never by ViD (EC-10.2)" ;; esac; done < "$W/cf"; }
    case $CMD in
      judged-pr)   # EC-3.4, EC-7.3.2: a hub pull request judged at a head
        [ $# -eq 4 ] || usage; N=${1#\#}; case $N in ''|*[!0-9]*) usage ;; esac; H=$2; V=$3; WHY=$(printf '%s' "$4" | tr '\t\r\n' '   ' | sed 's/^ *//; s/ *$//')
        case $V in fine|breaks) ;; *) usage ;; esac
        printf '%s\n' "$H" | grep -qE '^[0-9a-f]{40}$' || { printf '%s\n' "$H" | grep -qE '^[0-9a-f]{7,39}$' && _x=$(git --git-dir=.vid/hub.git rev-parse -q --verify "$H^{commit}" 2>/dev/null) && H=$_x; } ||
          die "$H is no head commit (40 hex, or a shorter one .vid/hub.git holds)"
        [ "$V" = fine ] || case $WHY in *' because '*) ;; *) die 'a break says what it breaks and why: "<what> because <why>"' ;; esac
        ME=$(c1me); [ -n "$ME" ] || die "judged-pr needs the system's name: the vid-ecosystem block's system: (ARCHITECTURE.md)"
        [ -n "$(hubname)" ] || die 'no hub is named: the vid-ecosystem block'"'"'s ecosystem:'
        R=$(c1verd "$N" "$H"); MD=$(ecomode)
        if [ -n "$R" ] && [ "$(printf '%s' "$R" | cut -f1)" = "$V" ] && [ "$(printf '%s' "$R" | cut -f2)" = "${WHY:--}" ]; then
          [ "$(printf '%s' "$R" | cut -f3)" = unposted ] && [ "$MD" = auto ] || { echo "ViD ecosystem: $ME's verdict on #$N at $(printf '%s' "$H" | cut -c1-12) is recorded already ($(printf '%s' "$R" | cut -f3)); nothing new"; exit 0; }
        else c1log judged-pr "$N" "$H" "$V" "${WHY:--}"; fi
        if [ "$MD" = auto ]; then c1post "$N" "$H" "$V" "$WHY"
        else echo "ViD ecosystem: $ME's verdict on #$N at $(printf '%s' "$H" | cut -c1-12) recorded, not posted ($MD); /vid:vid-ecosystem impact #$N post posts it at the owner's command"; fi
        exit 0 ;;

      impact)   # EC-7.1, EC-7.2: what a proposed change touches, on a payload or a hub pull request
        PR=''; POST=''
        case ${1:-} in
          '#'*) N=${1#\#}; case $N in ''|*[!0-9]*) usage ;; esac; case $# in 1) ;; 2) [ "$2" = post ] || usage; POST=1 ;; *) usage ;; esac; PR=1 ;;
          ''|-*) usage ;;
          *) [ $# -eq 1 ] || usage ;;
        esac
        mkdir -p "$W/new"; : > "$W/chg"
        if [ -n "$PR" ]; then   # EC-7.3.3: listed, fetched into .vid/hub.git in every mode (develop too), its comments read
          [ -n "$(hubname)" ] || die 'no hub is named: the vid-ecosystem block'"'"'s ecosystem:, or .vid/ecosystem'"'"'s hub:'
          sh "$HERE/github.sh" hub-list > "$W/hl" 2> "$W/e" || die "the hub could not be listed: $(head -n 1 "$W/e")"
          L=$(awk -F'\t' -v n="$N" '$1 == "pr" && $2 == n { print; exit }' "$W/hl"); [ -n "$L" ] || die "#$N is no open pull request of the hub $(hubname)"
          H=$(printf '%s\n' "$L" | cut -f3); BS=$(printf '%s\n' "$L" | cut -f4)
          sh "$HERE/github.sh" hub-fetch "$N" > /dev/null 2> "$W/e" || die "#$N could not be fetched into .vid/hub.git: $(head -n 1 "$W/e")"
          ECOMIRROR=fetched; export ECOMIRROR
          sh "$HERE/github.sh" hub-comments "$N" > "$W/hc" 2> "$W/e" || die "the comments of #$N could not be read: $(head -n 1 "$W/e")"
          hg cat-file -e "$BS^{commit}" 2>/dev/null || BS=refs/hub/main
          B=$(hg merge-base "$BS" "$H" 2>/dev/null) || die "#$N's head $H and its base share no commit in .vid/hub.git"
          hg diff --no-renames --name-status "$B" "$H" -- > "$W/ns" || die "#$N's change could not be read"
          awk -F'\t' '$2 !~ /^pages\// { print ($1 == "A" ? "added" : $1 == "D" ? "deleted" : "changed") "\t" $2 }' "$W/ns" > "$W/chg"
          while IFS='	' read -r _s _p; do [ "$_s" = deleted ] && continue; mkdir -p "$W/new/$(dirname "$_p")"; hubshow "$H" "$_p" > "$W/new/$_p" || die "$_p could not be read at #$N's head"; done < "$W/chg"
          ND=$W/new; HD="#$N at $(printf '%s' "$H" | cut -c1-12)"
        else
          c1cand "$1"; B=$(c1base); [ -n "$B" ] || die 'no hub main to read the payload against: no read yet (GitHub modes), or no clone: in .vid/ecosystem (develop)'
          while IFS= read -r _p; do if hubshow "$B" "$_p" > "$W/o1" 2>/dev/null; then cmp -s "$W/o1" "$CF/$_p" || printf 'changed\t%s\n' "$_p"; else printf 'added\t%s\n' "$_p"; fi; done < "$W/cf" > "$W/chg"
          ND=$CF; HD=payload
        fi
        # the indexes at the base, each record after its system's name; and those the change adds or changes (EC-5.2: their pins count too)
        : > "$W/ix"; : > "$W/ixn"
        for _p in $(hg ls-tree -r --name-only "$B" -- systems 2>/dev/null | grep -E '^systems/[^/]+/index\.md$'); do _s=${_p#systems/}; _s=${_s%/index.md}
          hubshow "$B" "$_p" > "$W/o1" && parse_form index "$W/o1" "$_p" "$_s" | grep -v '^unread ' | sed "s/^/$_s	/" >> "$W/ix"; done
        awk -F'\t' '$1 != "deleted" && $2 ~ /^systems\/[^\/]+\/index\.md$/ { print $2 }' "$W/chg" | while IFS= read -r _p; do _s=${_p#systems/}; _s=${_s%/index.md}
          parse_form index "$ND/$_p" "$_p" "$_s" | grep -v '^unread ' | sed "s/^/$_s	/"; done > "$W/ixn"
        cat "$W/ix" "$W/ixn" | awk -F'\t' '$2 == "consumes" { print $1 "\t" $3 "\t" $4 }' | sort -u > "$W/pins"
        : > "$W/why"; : > "$W/brk"; : > "$W/what"
        while IFS='	' read -r _s _p; do
          if [ "$_s" != deleted ]; then parse_path "$_p" "$ND/$_p" 2>/dev/null | sed -n 's/^unread /hard-break /p' >> "$W/brk"; fi   # EC-5.2: a line that does not parse
          if hubshow "$B" "$_p" > "$W/o1" 2>/dev/null; then :; else : > "$W/o1"; fi
          if [ "$_s" = deleted ]; then : > "$W/n1"; else cp "$ND/$_p" "$W/n1"; fi
          case $(formkind "$_p") in
            interface) _i=${_p#interfaces/}; _i=${_i%/interface.md}
              parse_form interface "$W/o1" "$_p" | grep -v '^unread ' > "$W/po"; parse_form interface "$W/n1" "$_p" | grep -v '^unread ' > "$W/pn"
              awk -F'\t' '$1 !~ /^(version|defined-at|contract|row)$/ { next }
                FILENAME == ARGV[1] { if ($1 == "version") { BV[$2] = 1; BS[$2] = $3; BU[$2] = $6 }; OS[$2] = OS[$2] "\n" $0; next }
                { if ($1 == "version") { NV[$2] = 1; NS[$2] = $3; NU[$2] = $6 }; NG[$2] = NG[$2] "\n" $0 }
                END { for (v in BV) { if (!(v in NV)) print "v\t" v "\tremoved"; else if (OS[v] != NG[v]) print "v\t" v "\tchanged" }
                  for (v in NV) if (!(v in BV)) print "v\t" v "\tadded"
                  for (v in BV) { w = ""; if (!(v in NV)) w = "removed"; else if (NS[v] == "retired" && BS[v] != "retired") w = "retired"
                      else if (BS[v] == "published" && NS[v] == "published" && NU[v] != "-" && (BU[v] == "-" || NU[v] < BU[v])) w = "served-until moved earlier, to " NU[v]
                    if (w != "") print "b\t" v "\t" w } }' "$W/po" "$W/pn" | sort > "$W/iv"
              awk -F'\t' -v i="$_i" '$1 == "v" { print "change " i " " $2 " " $3 }' "$W/iv" >> "$W/what"
              awk -F'\t' -v i="$_i" 'FILENAME == ARGV[1] { if ($1 == "b") B[$2] = $3; next } $2 == i && ($3 in B) { P[$3] = P[$3] (P[$3] == "" ? "" : ", ") $1 }
                END { for (v in B) if (P[v] != "") print "hard-break " i " " v " — " B[v] ", while " P[v] (index(P[v], ",") ? " pin" : " pins") " it" }' "$W/iv" "$W/pins" | sort >> "$W/brk"
              awk -F'\t' -v i="$_i" 'FILENAME == ARGV[1] { if ($1 == "v") C[$2] = 1; next }
                $2 == "consumes" && $3 == i { print $1 "\tpins " i " " $4 }
                $2 == "outside" && $4 == "version" && $5 == i && ($6 in C) { print $1 "\twaits on " i " " $6 " published (STAGE-" $3 ")" }' "$W/iv" "$W/ix" >> "$W/why" ;;
            system) _g=${_p#systems/}; _g=${_g%/system.md}
              parse_form system "$W/o1" "$_p" | grep '^gate	' > "$W/po"; parse_form system "$W/n1" "$_p" | grep '^gate	' > "$W/pn"
              awk -F'\t' 'FILENAME == ARGV[1] { O[$2] = $0; next } { N[$2] = $0 } END { for (g in O) if (O[g] != N[g]) print g; for (g in N) if (!(g in O)) print g }' "$W/po" "$W/pn" | sort > "$W/gc"
              sed "s#^#change gate $_g/#" "$W/gc" >> "$W/what"
              awk -F'\t' -v s="$_g" 'FILENAME == ARGV[1] { C[$1] = 1; next } $2 == "outside" && $4 == "gate" && $5 == s && ($6 in C) { print $1 "\twaits on gate " s "/" $6 " met (STAGE-" $3 ")" }' "$W/gc" "$W/ix" >> "$W/why" ;;
            outside) _o=${_p#outside/}; _o=${_o%.md}; echo "change outside/$_o" >> "$W/what"
              awk -F'\t' -v o="$_o" '$2 == "consumes-outside" && $3 == o { print $1 "\tcites outside/" o }' "$W/ix" >> "$W/why" ;;
          esac
        done < "$W/chg"
        # the result: its head line, the files, the changes, the systems named, the hard breaks, each system's verdict at the head
        printf 'impact %s on %s: %s file(s) changed\n' "$HD" "$(printf '%s' "$B" | cut -c1-12)" "$(grep -c . "$W/chg" | tr -d ' ')" > "$W/out"
        sed 's/^\([a-z]*\)	/file \1 /' "$W/chg" >> "$W/out"; cat "$W/what" >> "$W/out"
        awk -F'\t' '!U[$0]++ { if (!($1 in R)) { n++; S[n] = $1 }; R[$1] = R[$1] (R[$1] == "" ? "" : "; ") $2 } END { for (i = 1; i <= n; i++) print S[i] "\t" R[S[i]] }' "$W/why" | sort > "$W/named"
        if [ -s "$W/named" ]; then awk -F'\t' '{ print "system " $1 " — " $2 }' "$W/named" >> "$W/out"; else echo 'no system named' >> "$W/out"; fi
        if [ -s "$W/brk" ]; then cat "$W/brk" >> "$W/out"; else echo 'no hard break' >> "$W/out"; fi
        cut -f1 "$W/named" > "$W/vs"; ME=$(c1me); : > "$W/cv"
        if [ -n "$PR" ]; then H12=$(printf '%s' "$H" | cut -c1-12)
          # each comment that is a verdict (its first line `ViD <system> at <head12>: fine|breaks …`): the system, and its newest at this head
          # (every system that gave one, at any head, is listed; only those at this head count)
          awk -F'\t' -v h="$H12" -v A="$W/va" '{ b = $3; i = index(b, " / "); if (i) b = substr(b, 1, i - 1); if (b !~ /^ViD [A-Za-z0-9][A-Za-z0-9._-]* at [0-9a-f]+: (fine|breaks)/) next
              split(b, w, " "); s = w[2]; c = w[4]; sub(/:$/, "", c); if (length(c) != 12) next; print s > A; if (c != h) next
              r = substr(b, length("ViD " s " at " c ": ") + 1); if (r ~ /^fine/) { r = substr(r, 5); v = "fine" } else { r = substr(r, 7); v = "breaks" }
              sub(/^ +/, "", r); V[s] = v (r == "" ? "" : " — " r) } END { for (s in V) print s "\t" V[s] }' "$W/hc" > "$W/cv"
          [ ! -f "$W/va" ] || cat "$W/va" >> "$W/vs"
          [ -z "$ME" ] || [ -z "$(c1verd "$N" "$H")" ] || echo "$ME" >> "$W/vs"
        fi
        LC_ALL=C sort -u "$W/vs" | grep . | while IFS= read -r _s; do
          if [ -n "$PR" ] && [ "$_s" = "$ME" ] && R=$(c1verd "$N" "$H") && [ "$(printf '%s' "$R" | cut -f3)" = unposted ]; then
            _y=$(printf '%s' "$R" | cut -f2); [ "$_y" != - ] || _y=''; echo "verdict $_s $(printf '%s' "$R" | cut -f1)${_y:+ — $_y} (recorded here, not posted)"; continue; fi
          _v=$(awk -F'\t' -v s="$_s" '$1 == s { print $2; exit }' "$W/cv"); echo "verdict $_s ${_v:-not judged}"; done >> "$W/out"
        cat "$W/out"
        if [ -n "$POST" ]; then   # EC-7.3.2: this system's recorded verdict at the head, posted at the owner's command
          [ -n "$ME" ] || die "impact #$N post needs the system's name: the vid-ecosystem block's system: (ARCHITECTURE.md)"
          R=$(c1verd "$N" "$H"); [ -n "$R" ] || die "no verdict of $ME is recorded on #$N at its head $H12: sh checks/ecosystem.sh judged-pr #$N $H fine|breaks \"<why>\" first"
          if [ "$(printf '%s' "$R" | cut -f3)" = posted ]; then echo "ViD ecosystem: $ME's verdict on #$N at $H12 is posted already; nothing posted"; exit 0; fi
          _y=$(printf '%s' "$R" | cut -f2); [ "$_y" != - ] || _y=''; c1post "$N" "$H" "$(printf '%s' "$R" | cut -f1)" "$_y"
        fi
        exit 0 ;;

      lay)   # EC-6.4: the hand form — the candidate's files and the page laid out in <dir>, nothing sent
        NN=''; [ "${1:-}" != --n ] || { NN=${2:-}; case $NN in ''|*[!0-9]*) usage ;; esac; shift 2; }
        [ $# -eq 2 ] || usage; c1cand "$1"; DIR=$2
        [ ! -e "$DIR" ] || { [ -d "$DIR" ] && [ -z "$(ls -A "$DIR")" ]; } || die "$DIR holds files already: lay into a new or empty folder"
        sh "$0" impact "$CF" > "$W/imp" 2> "$W/e" || die "$(sed 's/^ViD ecosystem: refused — //' "$W/e" | head -n 1)"
        grep -q '^file ' "$W/imp" || die "the candidate changes nothing on the hub's main: nothing to propose"
        B=$(c1base); S=$(c1me); S=${S:-ecosystem}
        [ -n "$NN" ] || NN=$(( $(hg ls-tree --name-only "$B" pages/ 2>/dev/null | sed -n "s#^pages/vid-eco-$S-\([0-9][0-9]*\)\.html\$#\1#p" | sort -n | tail -n 1) + 1 ))
        PG=pages/vid-eco-$S-$NN.html; BR=vid-eco/$S-$NN
        sed 's/^file \([a-z]*\) /\1	/' "$W/imp" | grep -E '^(added|changed)	' > "$W/lf"
        esc() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }
        { printf '<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n<meta name="viewport" content="width=device-width, initial-scale=1">\n<title>ViD %s</title>\n' "$BR"
          printf '<style>body{font:15px/1.5 system-ui,sans-serif;max-width:56rem;margin:2rem auto;padding:0 16px;color:#1d1d1f;background:#fff}pre{background:#f4f4f5;padding:12px;overflow-x:auto;white-space:pre-wrap}h1{font-size:1.4rem}h2{font-size:1.1rem;margin-top:2rem}code{font-size:.95em}</style>\n</head>\n<body>\n'
          printf '<h1>A hub change proposed by %s, <code>%s</code></h1>\n<p>Against the hub&#39;s main at <code>%s</code>. ViD made this page from the change; the ecosystem owner accepts or not.</p>\n' "$S" "$BR" "$B"
          printf '<h2>What it touches (impact)</h2>\n<pre>\n'; esc < "$W/imp"; printf '</pre>\n<h2>The files</h2>\n'
          while IFS='	' read -r _s _p; do printf '<h3><code>%s</code>, %s</h3>\n<pre>\n' "$_p" "$_s"
            if hubshow "$B" "$_p" > "$W/o1" 2>/dev/null; then :; else : > "$W/o1"; fi; diff -u --label "a/$_p" --label "b/$_p" "$W/o1" "$CF/$_p" | esc; printf '</pre>\n'
          done < "$W/lf"
          printf '</body>\n</html>\n'; } > "$W/page" || die 'the page could not be made'
        mkdir -p "$DIR" || die "$DIR could not be made"
        while IFS= read -r _p; do mkdir -p "$DIR/$(dirname "$_p")" && cp "$CF/$_p" "$DIR/$_p" || die "$_p could not be laid out in $DIR"; done < "$W/cf"
        mkdir -p "$DIR/pages" && cp "$W/page" "$DIR/$PG" || die "the page could not be laid out in $DIR"
        echo "ViD ecosystem: laid out in $DIR: $(grep -c . "$W/cf" | tr -d ' ') file(s) and $PG; nothing sent. A person opens the pull request on $(hubname) from a branch $BR into main, the page committed with the files."
        cat "$W/imp"; exit 0 ;;
    esac ;;

  # ---- lane C2: accept landscape ----
  accept)   # EC-8: the ecosystem owner's verb, on the owner's own command, the hub alone, in every mode (develop's stated exception)
    N=${1:-}; N=${N#\#}; case $N in ''|*[!0-9]*) usage ;; esac
    case $# in 1) A12=''; WORDS='' ;; 3) A12=$2; WORDS=$3 ;; *) usage ;; esac
    if [ $# -eq 3 ]; then printf '%s\n' "$A12" | grep -qxE '[0-9a-f]{12}' || die "accept #$N: the head is its first 12 hex, as the page shows it: nothing merged"
      [ -n "$(printf '%s' "$WORDS" | tr -d '[:space:]')" ] || die "accept #$N: the owner's words are empty: nothing merged"; fi
    HB=$(hubname); [ -n "$HB" ] || die "accept #$N: no hub is named (the vid-ecosystem block's ecosystem:, or .vid/ecosystem's hub:)"
    G() { sh "$HERE/github.sh" "$@"; }
    # apage <n>: EC-8.1, 8.2 — the hub listed and fetched into .vid/hub.git (develop too, never the owner's clone), the pull request's
    # comments read (every page), check and impact run on its files at its head against the hub's main as fetched; the page in $W/page.
    # Sets AM (the main), AH (the head), AK (check's exit, a hard break when not 0), AI (impact's exit)
    apage() { G hub-list > "$W/al" 2> "$W/ae" || die "accept #$1: the hub could not be listed: $(tail -n 1 "$W/ae")"
      AM=$(awk -F'\t' '$1 == "main" { print $2; exit }' "$W/al")
      AH=$(awk -F'\t' -v n="$1" '$1 == "pr" && $2 == n { print $3; exit }' "$W/al"); [ -n "$AH" ] || die "accept #$1: the hub $HB has no open pull request #$1"
      G hub-fetch "$1" > /dev/null 2> "$W/ae" || die "accept #$1: the hub could not be fetched: $(tail -n 1 "$W/ae")"
      [ "$(git --git-dir=.vid/hub.git rev-parse -q --verify refs/hub/main)" = "$AM" ] && [ "$(git --git-dir=.vid/hub.git rev-parse -q --verify "refs/hub/pr/$1")" = "$AH" ] ||
        die "accept #$1: the hub moved while it was fetched: run it again"
      G hub-comments "$1" > "$W/ac" 2> "$W/ae" || die "accept #$1: the pull request's comments could not be read: $(tail -n 1 "$W/ae")"
      ECOMIRROR=fetched; ECOMAIN=$AM; export ECOMIRROR ECOMAIN; H12=$(printf %.12s "$AH")
      MB=$(hg merge-base "$AM" "$AH") || die "accept #$1: the head and the main share no commit"
      hg diff-tree -r --no-renames --name-status "$MB" "$AH" > "$W/ad" || die "accept #$1: the change could not be read"
      rm -rf "$W/cand"; mkdir -p "$W/cand"; : > "$W/ax"
      # the candidate holds what a system reads, the forms' files alone (formkind): pages/ (ViD's page), an interface's changes/ (the
      # engineer's, EC-10.2) and the hub's own files stay out, as impact refuses them in a payload; the page lists them from the change
      while IFS='	' read -r st p; do [ "$st" = D ] && continue; [ -n "$(formkind "$p")" ] || continue
        mkdir -p "$W/cand/$(dirname "$p")"; hubshow "$AH" "$p" > "$W/cand/$p"; done < "$W/ad"
      AK=0; sh "$0" check "$W/cand" > "$W/ak" 2>&1 || AK=$?
      # EC-5.2's removal, for a whole interface file deleted (a candidate folder holds no deletion): refused while an index pins it,
      # one of the main's or one the pull request adds or changes (its pins read with the main's, as check reads them)
      { hg ls-tree -r --name-only "$AM" -- systems | awk '/^systems\/[^\/]+\/index\.md$/ { print "m\t" $0 }'
        awk -F'\t' '$1 != "D" && $2 ~ /^systems\/[^\/]+\/index\.md$/ { print "c\t" $2 }' "$W/ad"; } > "$W/axl"
      for p in $(awk -F'\t' '$1 == "D" && $2 ~ /^interfaces\/[^\/]+\/interface\.md$/ { print $2 }' "$W/ad"); do i=${p#interfaces/}; i=${i%/interface.md}
        while IFS='	' read -r xs x; do if [ "$xs" = m ]; then hubshow "$AM" "$x" > "$W/ix" || continue; else cp "$W/cand/$x" "$W/ix" || continue; fi
          parse_path "$x" "$W/ix" | awk -F'\t' -v i="$i" '$1 == "consumes" && $2 == i { f = 1 } END { exit !f }' &&
            { echo "refused: $p deleted while $x$([ "$xs" = m ] || printf ' (added or changed by this pull request)') pins $i"; AK=1; }; done < "$W/axl"; done >> "$W/ak"
      # with no form's file in the candidate (a deletion alone, or the hub's own files alone) impact has no file to judge
      AI=0; if [ -n "$(find "$W/cand" -type f | head -n 1)" ]; then sh "$0" impact "$W/cand" > "$W/ai" 2>&1 || AI=$?; else echo 'no file to judge' > "$W/ai"; fi
      # what the change is, and whether the merge is a ratification (a new interface, a new major version, a join, a retirement)
      : > "$W/aw"; RAT=''
      while IFS='	' read -r st p; do case $p in
        interfaces/*/interface.md) i=${p#interfaces/}; i=${i%/interface.md}
          case $st in A) echo "new interface $i — needs your ratification"; RAT=1 ;; D) echo "interface $i removed — needs your ratification"; RAT=1 ;;
            *) hubshow "$MB" "$p" > "$W/v0"; hubshow "$AH" "$p" > "$W/v1"
              parse_form interface "$W/v0" "$p" | awk -F'\t' '$1 == "version" { print $2 "\t" $3 }' > "$W/s0"
              parse_form interface "$W/v1" "$p" | awk -F'\t' '$1 == "version" { print $2 "\t" $3 }' > "$W/s1"
              awk -F'\t' -v i="$i" 'FILENAME == ARGV[1] { o[$1] = $2; next } !($1 in o) { print "new major version " i " " $1 " — needs your ratification"; next }
                $2 == "retired" && o[$1] != "retired" { print "retirement of " i " " $1 " — needs your ratification" }' "$W/s0" "$W/s1" > "$W/vk"
              awk -F'\t' -v i="$i" 'FILENAME == ARGV[1] { n[$1] = 1; next } !($1 in n) { print "version " i " " $1 " removed — needs your ratification" }' "$W/s1" "$W/s0" >> "$W/vk"
              if [ -s "$W/vk" ]; then cat "$W/vk"; RAT=1; else echo "additive change to $i — a check, no ratification"; fi ;;
          esac ;;
        interfaces/*/changes/*) echo "the provider team's schema difference, $p" ;;
        systems/*/index.md) s=${p#systems/}; s=${s%/index.md}
          if [ "$st" = A ] && [ -z "$(hg ls-tree --name-only "$MB" -- "systems/$s/")" ]; then echo "join of $s — needs your ratification"; RAT=1; else echo "$s's index changed — a check, no ratification"; fi ;;
        systems/*/system.md) s=${p#systems/}; s=${s%/system.md}; echo "gate lines of $s (system.md) — a check, no ratification" ;;
        outside/*.md) echo "notice of ${p%.md} — a check, no ratification" ;;
        pages/*) ;;
        *) echo "$p ($( case $st in A) echo added ;; D) echo deleted ;; *) echo changed ;; esac))" ;;
      esac; done < "$W/ad" > "$W/aw"
      # the systems: each folder of systems/ at the main or the head, and each that commented; a verdict only from a comment naming this head
      { hg ls-tree -r --name-only "$AM" -- systems; hg ls-tree -r --name-only "$AH" -- systems; } | sed -n 's#^systems/\([^/]*\)/.*#\1#p' > "$W/as"
      awk -F'\t' -v h="$H12" -v H="$AH" 'FILENAME == ARGV[1] { if (!($1 in S)) { S[$1] = 1; o[++n] = $1 }; next }
        $1 == "comment" && match($3, /^ViD [A-Za-z0-9._-]+ at [0-9a-f]+: /) { s = substr($3, 5); sub(/ .*/, "", s); c = substr($3, 9 + length(s)); c = substr(c, 1, index(c, ":") - 1)
          if (c != h && c != H) next; r = substr($3, RLENGTH + 1); if (r !~ /^(fine|breaks)/) next; V[s] = r; if (!(s in S)) { S[s] = 1; o[++n] = s } }
        END { for (k = 1; k <= n; k++) { s = o[k]; if (s in V) { if (V[s] ~ /^fine/) print "  " s ": fine"; else print "  " s ": " V[s] } else print "  " s ": not judged" } }' "$W/as" "$W/ac" > "$W/av"
      { printf 'ViD ecosystem: accept #%s at %s — the hub %s, its main %s\n' "$1" "$H12" "$HB" "$(printf %.12s "$AM")"
        echo 'The change:'; if [ -s "$W/aw" ]; then sed 's/^/  /' "$W/aw"; else echo '  (no file of the hub changed)'; fi
        if [ -n "$RAT" ]; then echo 'Ratification: needed — your merge of it is the ratification'; else echo 'Ratification: not needed — the merge is a check'; fi
        awk -F'\t' '$2 ~ /^interfaces\/[^\/]+\/interface\.md$/ && $1 != "D" { i = $2; sub(/^interfaces\//, "", i); sub(/\/interface\.md$/, "", i); I[i] = 1 }
          $2 ~ /^interfaces\/[^\/]+\/changes\/./ && $1 != "D" { i = $2; sub(/^interfaces\//, "", i); sub(/\/.*/, "", i); C[i] = C[i] (C[i] == "" ? "" : ", ") $2 }
          END { for (i in I) { if (!h++) print "The schema difference (changes/<release>.md, an engineer of the provider team'"'"'s; nothing is refused for it):"
            if (i in C) print "  " i ": carries " C[i]; else print "  " i ": carries no changes/<release>.md" } }' "$W/ad"
        printf 'Each system, by the comments naming %s:\n' "$H12"; if [ -s "$W/av" ]; then cat "$W/av"; else echo '  (no system)'; fi
        if [ "$AI" = 0 ]; then echo 'What impact names:'; if [ -s "$W/ai" ]; then sed 's/^/  /' "$W/ai"; else echo '  (nothing)'; fi
        else echo "Impact: could not run — $(head -n 1 "$W/ai")"; fi
        if [ "$AK" = 0 ]; then echo 'Check: passes'; else echo 'Check: refused — a hard break; it stays refused until the pull request changes:'; sed 's/^/  /' "$W/ak"; fi
        if [ "$AK" = 0 ] && [ "$AI" = 0 ]; then printf 'To accept it: /vid:vid-ecosystem accept #%s %s "<your words>"\n' "$1" "$H12"
        else echo 'Not to be accepted as it stands.'; fi; } > "$W/page"; }
    apage "$N"
    if [ $# -eq 1 ]; then cat "$W/page"; exit 0; fi
    # EC-8.4: the owner's words at that head — refused, the page shown again, when the head moved, on a hard break, or when the main
    # moved since the check; else merged at exactly that head (gh pr merge --merge --match-head-commit), the words posted, recorded
    [ "$H12" = "$A12" ] || { cat "$W/page"; die "accept #$N: the pull request's head moved, $A12 named and $H12 now: read the page above; nothing merged"; }
    [ "$AK" = 0 ] || { cat "$W/page"; die "accept #$N: check refuses a hard break: nothing merged"; }
    [ "$AI" = 0 ] || { cat "$W/page"; die "accept #$N: impact could not run: nothing merged"; }
    M2=$(G hub-list --main 2> "$W/ae" | awk -F'\t' '$1 == "main" { print $2; exit }'); [ -n "$M2" ] || die "accept #$N: the hub's main could not be listed again: $(tail -n 1 "$W/ae"); nothing merged"
    if [ "$M2" != "$AM" ]; then echo "ViD ecosystem: the hub's main moved since the check, $(printf %.12s "$AM") to $(printf %.12s "$M2"): the page again, at the new main" >&2
      sh "$0" accept "#$N" || true; die "accept #$N: the hub's main moved since the check: nothing merged"; fi
    ADM=''; [ "$(ekey bypass)" != yes ] || ADM=--admin   # decision E13: the owner the ruleset's bypass actor, .vid/ecosystem's bypass: yes
    G hub-merge "$N" "$AH" --words "$WORDS" $ADM > "$W/am" 2> "$W/ae" || { cat "$W/page"; die "accept #$N: not merged: $(tail -n 1 "$W/ae")"; }
    WQ=$(printf '%s' "$WORDS" | tr '\t\r\n' '   ')
    mkdir -p .vid/hub; printf '%s\taccepted\t%s\t%s\t%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$N" "$AH" "$WQ" >> .vid/hub/log
    { printf 'Accepted by the ecosystem owner at %s, in their words: "%s"\n\nThe consequences, as accept showed them:\n\n' "$H12" "$WQ"
      grep -v '^To accept it: ' "$W/page" | sed 's/^/    /'; } > "$W/body"
    P='the owner'"'"'s words and the consequences posted on it'; G hub-comment "$N" --body-file "$W/body" > /dev/null 2> "$W/ae" || P="the comment not posted ($(tail -n 1 "$W/ae")): post the owner's words by hand"
    echo "ViD ecosystem: accepted $HB #$N, merged at $H12$([ -z "$ADM" ] || printf ' with --admin (the owner is the ruleset'"'"'s bypass actor, .vid/ecosystem bypass: yes)'); $P; recorded in .vid/hub/log"; exit 0 ;;

  landscape)   # EC-9.1.2: the system landscape as a Mermaid C4 diagram from the hub's files at one commit, printed, never committed
    [ $# -le 1 ] || usage; HB=$(hubname); [ -n "$HB" ] || die 'there is no hub named to draw (the vid-ecosystem block'"'"'s ecosystem:, or .vid/ecosystem'"'"'s hub:)'
    M=${1:-$(hubmain)}; [ -n "$M" ] || die "there is no hub to draw: the mirror holds no main of $HB (no read yet, or no clone: in .vid/ecosystem)"
    M=$(hg rev-parse -q --verify "$M^{commit}" 2>/dev/null) || die "the mirror of the hub holds no commit $1"
    hg ls-tree -r --name-only "$M" > "$W/ls" || die "the hub's tree at $M cannot be read"
    while IFS= read -r p; do [ -n "$(formkind "$p")" ] || continue; hubshow "$M" "$p" > "$W/f" || continue
      parse_path "$p" "$W/f" | awk -v p="$p" '/^unread / { print "unread\t" $0; next } { print p "\t" $0 }'; done < "$W/ls" > "$W/r"
    awk -F'\t' -v hub="$HB" -v m="$(printf %.12s "$M")" '
      function al(k, s) { gsub(/[^A-Za-z0-9]/, "_", s); return k s }
      function q(s) { gsub(/"/, "'"'"'", s); return s }
      function sys(s) { if (s != "" && !(s in SY)) { SY[s] = 1; SO[++ns] = s } }
      function add(a, s, t) { D[a] = D[a] (D[a] == "" ? "" : "; ") s }
      $1 == "unread" { U[++nu] = $2; next }
      $1 ~ /^systems\// { s = $1; sub(/^systems\//, "", s); sub(/\/.*/, "", s); sys(s) }
      $1 == "ECOSYSTEM.md" && $2 == "person" { PR[++np] = $3; PU[np] = $4; n = split($4, u, " "); for (i = 1; i <= n; i++) sys(u[i]); next }
      $1 ~ /^interfaces\// && $2 == "provider" { i = $1; sub(/^interfaces\//, "", i); sub(/\/.*/, "", i); PV[i] = $3; sys($3); IO[++ni] = i; next }
      $1 ~ /^interfaces\// && $2 == "version" { i = $1; sub(/^interfaces\//, "", i); sub(/\/.*/, "", i); VS[i] = VS[i] (VS[i] == "" ? "" : ", ") $3 " " $4
        n = substr($3, 2) + 0; if (!(i in FV) || n < FN[i]) { FV[i] = $3; FN[i] = n }; next }
      $1 ~ /^interfaces\// && $2 == "defined-at" { i = $1; sub(/^interfaces\//, "", i); sub(/\/.*/, "", i); DR[i, $3] = $5; next }
      $1 ~ /\/index\.md$/ && $2 == "consumes" { s = $1; sub(/^systems\//, "", s); sub(/\/.*/, "", s); CO[++nc] = s "\t" $3 "\t" $4; next }
      $1 ~ /\/index\.md$/ && $2 == "consumes-outside" { s = $1; sub(/^systems\//, "", s); sub(/\/.*/, "", s); CX[++nx] = s "\t" $3; XS[$3] = 1; next }
      $1 ~ /\/system\.md$/ && $2 == "gate" { s = $1; sub(/^systems\//, "", s); sub(/\/.*/, "", s); add(s, "gate " $3 " " $5 ", due " $4); next }
      $1 ~ /^outside\// && $2 == "steward" { x = $1; sub(/^outside\//, "", x); sub(/\.md$/, "", x); ST[x] = $3; XS[x] = 1; sys($3); next }
      $1 ~ /^outside\// { x = $1; sub(/^outside\//, "", x); sub(/\.md$/, "", x); XS[x] = 1; next }
      END { print "```mermaid"; print "C4Context"; printf "  title The ecosystem of %s at %s\n", hub, m
        for (k = 1; k <= ni; k++) { i = IO[k]; add(PV[i], "provides " i " (" VS[i] "; first " FV[i] (DR[i, FV[i]] == "" ? "" : ": " DR[i, FV[i]]) ")") }
        for (k = 1; k <= np; k++) printf "  Person(%s, \"%s\", \"uses %s\")\n", al("p", k), q(PR[k]), q(PU[k])
        for (k = 1; k <= ns; k++) { s = SO[k]; printf "  System(%s, \"%s\", \"%s\")\n", al("s_", s), q(s), q(D[s]) }
        for (x in XS) printf "  System_Ext(%s, \"%s\", \"an outside system%s\")\n", al("x_", x), q(x), (x in ST ? ", stewarded by " q(ST[x]) : "")
        for (k = 1; k <= np; k++) { n = split(PU[k], u, " "); for (j = 1; j <= n; j++) printf "  Rel(%s, %s, \"uses\")\n", al("p", k), al("s_", u[j]) }
        for (k = 1; k <= nc; k++) { split(CO[k], c, "\t"); if (c[2] in PV) printf "  Rel(%s, %s, \"%s %s\")\n", al("s_", c[1]), al("s_", PV[c[2]]), q(c[2]), q(c[3])
          else printf "  %%%% %s pins %s %s, which has no interface file at this commit\n", c[1], c[2], c[3] }
        for (k = 1; k <= nx; k++) { split(CX[k], c, "\t"); printf "  Rel(%s, %s, \"outside/%s\")\n", al("s_", c[1]), al("x_", c[2]), q(c[2]) }
        for (x in ST) printf "  Rel(%s, %s, \"stewards\")\n", al("s_", ST[x]), al("x_", x)
        for (k = 1; k <= nu; k++) printf "  %%%% %s\n", U[k]
        print "```" }' "$W/r"; exit 0 ;;

  *) usage ;;
esac
