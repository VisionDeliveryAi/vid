#!/bin/sh
# Purpose: the ticket side's shared helpers (0.26.10.28.4, 9.3 R3, R4, M3, M4), each once: put, the settings reader, the plan-block reader, the
# row-range expander, date to seconds, the timestamp, the answers not given by the owner (0.26.10.29.5, DP-1 R4), the event writer, the lock, the scratch copy's list (FP-P2 F-052) and the stopped landing's recovery (FP-P2 OW-5) and the slow commands' times (BL-B1 R7, took). Each of the 13 ticket scripts, and decisions.sh, loads it from
# beside itself, `. "$HERE/lib.sh"`, after setting HERE; loaded, it defines these, sets one trap (mustread's, below) and runs nothing else. plan.sh
# and develop's own scripts keep their own.
# serves: tickets
# mvr <from> <to> (0.26.11.1.4, R6): the rename tried up to 5 times, 1 s apart, since a synced folder may refuse one for a moment; if every try fails,
# non-zero, with the source and the target as they were. No copy fallback: a record copied over would be seen half written
mvr() { _mn=1; until mv -f "$1" "$2"; do [ "$_mn" -lt 5 ] || return 1; _mn=$((_mn + 1)); sleep 1; done; }
# put <file>: stdin into a dot file beside it, then renamed in through mvr, so a record is replaced whole and never emptied first (0.26.10.28.1, F3)
put() { _p=$(dirname "$1")/.put.$$.$(basename "$1"); cat > "$_p" && mvr "$_p" "$1"; }
# vid_scratch <dest> [<one more name pattern>] (FP-P2 F-052): .vid/ copied into <dest>/.vid for a dry run's or a re-plan check's scratch repository,
# by the one list of what such a copy leaves out: code, spec.git, results, shares (every share bundle, which no dry run reads), landing (a
# stopped landing's mark), replaced (the records a restore kept aside) and the live locks (*.lock, *.lock.steal). The pattern given leaves
# out its names too (replan.sh's second copy, .proposal.*). Run at the project's top level
vid_scratch() { mkdir -p "$1/.vid" || return 1; for _se in .vid/* .vid/.[!.]*; do [ -e "$_se" ] || continue
  case ${_se#.vid/} in code|spec.git|results|shares|landing|replaced|*.lock|*.lock.steal) continue ;; esac
  if [ -n "${2:-}" ]; then case ${_se#.vid/} in $2) continue ;; esac; fi; cp -R "$_se" "$1/.vid/" || return 1; done; }
# landing_recover (FP-P2 OW-5): one file test, .vid/landing/ in the folder it runs in; only when it exists, land.sh recover beside this file,
# which rolls back a landing stopped from outside (or leaves a running one); a failed recovery ends the entry with its line. Called at the
# top of the named entries alone (connect.sh start, round.sh, queue.sh answer, github.sh tw-hand, next-move.sh call, land.sh <n> and
# draft), never on this file's loading, so never part way through a command, inside a git hook or under the watcher
landing_recover() { [ -d .vid/landing ] || return 0; sh "$HERE/land.sh" recover || exit 1; }
# EXPORTP (BL-B1 R5.1): the paths github.sh spec-export copies into the export (R2's), the one list: spec-export reads it, and the re-plan's
# fingerprint (replan.sh content) reads the same, never a second copy
EXPORTP='PRD.md DECISIONS.md BASELINE.md ARCHITECTURE.md design/ GRADING-CHECKLIST.md INVENTORY.md STAGES.md'
# skey <key>: .vid/tw/settings' value of `<key>:`, its trailing space trimmed; twkey, the same
skey() { sed -n "s/^$1:[[:space:]]*//p" .vid/tw/settings 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//'; }
twkey() { skey "$1"; }
# ghmode (GitHub manual, GM-1 S1): the GitHub mode, the owner's newest `setup-answered key=github-mode` line of .vid/plan/setup:
# auto, team (FB-1 C1: retired, an old project's answer, which connect.sh start refuses) or manual; none with no answer (a `github-mode:` line written by hand is no answer). manual: in GitHub manual, or in
# a call /vid mode marks as its own switch to or re-take of GitHub manual (VID_CALLER=mode), which reads under manual's rules
# before the mode is recorded; never in /vid mode's switch to GitHub auto (GM-4 F13, VID_CALLER=mode-auto), which reads under
# auto's rules before the mode is recorded. Every script asks these, never the setup or the caller mark itself (GM-4 F10)
ghmode() { _gm=$(sed -n 's/^setup-answered key=github-mode value="\([a-z]*\)".*/\1/p' .vid/plan/setup 2>/dev/null | tail -n 1); case $_gm in auto|team|manual) echo "$_gm" ;; *) echo none ;; esac; }
# FB-3 A1.6: ownask <n>, an ask number of ViD's own, ten digits beginning with 0 (a stage's grade 0900<N><c>, an owner's grade ask 091<k>, in
# GitHub manual): no issue on GitHub has it, by text or by value
ownask() { case ${1:-} in 0[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) return 0 ;; esac; return 1; }
manual() { case ${VID_CALLER:-} in mode) return 0 ;; mode-auto) return 1 ;; esac; [ "$(ghmode)" = manual ]; }
# onrec (FB-3 C3): the tickets on ViD's record, one number a line: each .vid/tw/log publishes and does not withdraw, whatever its
# labels on GitHub. A ticket is one of these or an issue labelled <prefix>ticket, in every reader, both modes
onrec() { awk '$1 == "published" && $2 ~ /^[0-9]+$/ { P[$2] = 1 } $1 == "withdrawn" { delete P[$2] } END { for (n in P) print n }' .vid/tw/log 2>/dev/null | sort -n; }
# applied (GM-4 F8): the commit the team has, one line, the one reader of it: in GitHub manual the first line of .vid/tw/applied
# (GM M3: every change reaches the team only through the apply), nothing when none is recorded; in every other mode HEAD, where every
# commit of ViD's is exported as it is made, so no record is kept there. A reader that must know there is no recorded version in
# GitHub manual checks manual and an empty applied
applied() { if manual; then sed -n '1s/[[:space:]]*$//p' .vid/tw/applied 2>/dev/null; else git rev-parse -q --verify HEAD 2>/dev/null; fi; }
# FB-4 B1: which commit's spec the code repository's folder holds, in GitHub manual with layout: one, from the read github.sh spec-folder
# keeps, .vid/round/folder (its first line `main TAB <main's commit> TAB <repo> TAB <path>`, then `<blob id> TAB <path from the folder>`),
# names and ids alone. folderpath: the setup's spec-path:, docs/specs while missing. folderis [<commit>]: one line, `is <commit> …`,
# `none` or `absent` (no PRD.md at the folder's top, or no folder); nothing in another mode or layout, with no read kept or one of
# another folder. Of the seven spec files at the folder's top, those it holds: every commit HEAD reaches, newest first, and <commit> (the
# applied one when not given), at which each has that blob; a commit an export line of .vid/tw/log names by from=, whose copy in
# .vid/spec.git has those blobs (the export's blanked words), counts, and each commit with the same files as it. Whatever else the folder holds is never compared
folderpath() { _fd=$(skey spec-path); _fd=${_fd:-docs/specs}; printf '%s\n' "${_fd%/}"; }
folderis() { manual && [ "$(skey layout)" = one ] && [ -s .vid/round/folder ] && [ "$(sed -n 1p .vid/round/folder | cut -f4)" = "$(folderpath)" ] || return 0
  _fi=$(awk -F'\t' 'NR > 1 && $2 ~ /^(PRD|DECISIONS|BASELINE|ARCHITECTURE|GRADING-CHECKLIST|INVENTORY|STAGES)\.md$/ { print $2 "=" $1 }' .vid/round/folder | paste -sd ' ' -)
  case " $_fi" in *' PRD.md='*) ;; *) echo absent; return 0 ;; esac
  _fq='function ask(n,   i, a, f) { n = split(W, a, " "); for (i = 1; i <= n; i++) { f = a[i]; sub(/=.*/, "", f); print $1 ":" f, f, $1 ($2 == "" ? "" : " " $2) } }'
  { { git rev-list --topo-order HEAD; [ -z "${1-$(applied)}" ] || git rev-parse -q --verify "${1-$(applied)}^{commit}"; } 2>/dev/null | awk -v W="$_fi" "$_fq"' { ask() }' | git cat-file --batch-check='%(objectname) %(rest)' | sed 's/^/C /'
    [ ! -d .vid/spec.git ] || awk '$1 == "export" { for (i = 3; i <= NF; i++) if ($i ~ /^from=/ && !U[$2, $i]++) print $2, substr($i, 6) }' .vid/tw/log 2>/dev/null | awk -v W="$_fi" "$_fq"' { ask() }' |
      git --git-dir=.vid/spec.git cat-file --batch-check='%(objectname) %(rest)' 2>/dev/null | sed 's/^/X /'
  } | awk -v W="$_fi" 'BEGIN { n = split(W, a, " "); for (i = 1; i <= n; i++) { F[i] = a[i]; sub(/=.*/, "", F[i]); B[F[i]] = a[i]; sub(/.*=/, "", B[F[i]]); S = S " " B[F[i]] } OK[S] = 1 }
    $1 == "C" && NF == 4 { if (!($4 in K)) { K[$4] = 1; O[++k] = $4 } I[$4, $3] = $2 }
    $1 == "X" && NF == 5 && B[$3] == $2 && ++N[$4, $5] == n { E[$5] = 1 }
    function sig(c,   i, s) { s = ""; for (i = 1; i <= n; i++) s = s " " I[c, F[i]]; return s }
    END { for (c in E) if (c in K) OK[sig(c)] = 1; r = ""; for (i = 1; i <= k; i++) if (sig(O[i]) in OK) r = r " " O[i]; print (r == "" ? "none" : "is" r) }'; }
# FP-P1 F-43: fownd, after ViD's own publish into this folder (the log's newest spec-published line for it, not by=hand), the folder read
# against that export itself, each of its files by name and id, one missing counted, before holds is taken: while it differs, one
# `differs` line, never --applied: its pull request open in the read (.vid/round/read), not merged yet; else the files that differ.
# Returns 1, saying nothing, with no such publish or with the folder equal to it. The export's names are read raw (-z), as the folder's
# read holds them, never in git's quoted form
fownd() { _ol=$(sed -n '/^spec-published /{s/ words=".*//;p;}' .vid/tw/log 2>/dev/null | awk -v p="path=$_fp" '{ for (i = 2; i <= NF; i++) if ($i == p) l = $0 } END { print l }')
  case $_ol in ''|*' by=hand'*) return 1 ;; esac
  _oe=$(printf '%s\n' "$_ol" | sed -n 's/.* export=\([0-9a-f]*\) .*/\1/p'); _op=$(printf '%s\n' "$_ol" | sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p')
  _og=.vid/spec.git; [ -d "$_og" ] || _og=$(git rev-parse --git-dir); _ox=$(git --git-dir="$_og" rev-parse -q --verify "$_oe^{commit}" 2>/dev/null) || return 1
  _od=$(git --git-dir="$_og" ls-tree -r -z "$_ox" | tr '\000' '\n' | awk -F'\t' 'FILENAME == ARGV[1] { if (FNR > 1) F[$2] = $1; next } { split($1, m, " "); if (F[$2] != m[3]) print $2 }' .vid/round/folder - | paste -sd , - | sed 's/,/, /g')
  [ -n "$_od" ] || return 1
  if [ -n "$_op" ] && awk -F'\t' -v p="$_op" '$1 == "open" && $2 == p { f = 1 } END { exit !f }' .vid/round/read 2>/dev/null; then
    printf 'differs\t%s on main: pull request #%s (export %s) is not merged yet\n' "$_fp" "$_op" "$_oe"
  else printf "differs\t%s on main: %s: changed since ViD's publish of export %s\n" "$_fp" "$_od" "$_oe"; fi; }
# foldersay [<commit>]: what folderis says, in words, `<holds|differs|is|none|absent> TAB <words>`, the folder first: holds, the commit (the
# applied one when not given) is of them, or is a take-over commit (kept under refs/vid/applied/) made on one of them; differs, it is not; is, no commit to compare with
# (FP-P1 F-43: fownd first, so after ViD's own publish a folder not equal to it is never offered --applied)
foldersay() { _fc=${1-$(applied)}; _fr=$(folderis "$_fc"); _fp=$(folderpath); [ -z "$_fc" ] || _fc=$(git rev-parse -q --verify "$_fc^{commit}" 2>/dev/null) || _fc=''
  [ -n "$_fr" ] || return 0; ! fownd || return 0
  case $_fr in
    none) printf "none\t%s on main holds no one commit's spec: its files are of more than one commit, or changed there\n" "$_fp"; return 0 ;;
    absent) printf 'absent\t%s is not on main, or holds no PRD.md there: if the team reads the spec in another folder, sh checks/planner.sh setup spec-path <folder> --words "<their words>" names it\n' "$_fp"; return 0 ;; esac
  _fr=${_fr#is }; _fn=$(printf %.12s "$_fr"); _fw="the spec of $_fn"; [ "${_fr##* }" = "$_fr" ] || _fw="the spec of $_fn (the newest of $(echo "$_fr" | wc -w | tr -d ' ') commits with the same files, the oldest $(printf %.12s "${_fr##* }"))"
  _ft=''; if [ -n "$_fc" ] && git for-each-ref --format='%(objectname)' refs/vid/applied/ 2>/dev/null | grep -qx "$_fc"; then _ft=$(git rev-parse -q --verify "$_fc^1" 2>/dev/null) || _ft=''; fi
  case " $_fr " in *" ${_fc:--} "*|*" ${_ft:--} "*) printf 'holds\t%s on main holds the spec of the applied version, %.12s\n' "$_fp" "$_fc"; return 0 ;; esac
  if [ -n "$_fc" ]; then printf 'differs\t%s on main holds %s, not of the applied version %.12s: if the published tickets were written from that one, /vid mode manual --applied %s is the answer\n' "$_fp" "$_fw" "$_fc" "$_fn"
  else printf 'is\t%s on main holds %s: if the published tickets were written from it, --applied %s names it\n' "$_fp" "$_fw" "$_fn"; fi; }
# engnone (FB-3 E2): no engines line on the handed record; ENGASK, the line that says so, with its command (both modes)
engnone() { [ -z "$(sed -n 's/^engines \(.*\) | stand-in.*/\1/p' .vid/tw/handed 2>/dev/null | tail -n 1)" ]; }
ENGASK='engines not named — /vid:vid-accept-step engines "<primary> <other>…" "<words>"'
# plan_block [<RUN-STATE>]: the vid-plan block's lines under "## The plan", strict fence, trailing space trimmed: plan.sh's `block`, whose hash is the plan's
plan_block() { [ -f "${1:-.vid/RUN-STATE.md}" ] || return 0; awk '/^## The plan/ { s = 1; next } s && /^## / { exit } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b { print }' "${1:-.vid/RUN-STATE.md}" | sed 's/[[:space:]]*$//'; }
# specfiles (FB-7 D2): the spec's files, the one list: the ticket writer's gate, and a refused recording of decisions, which waits for them
specfiles() { printf '%s\n' PRD.md INVENTORY.md STAGES.md GRADING-CHECKLIST.md ARCHITECTURE.md PLAN.md DECISIONS.md BASELINE.md CLAUDE.md design
  sed -n 's/.*|[[:space:]]*golden:[[:space:]]*\([^ |]*\).*/\1/p' INVENTORY.md 2>/dev/null | sort -u; }
# rkey: the round's refusal key: the plan block, the handed record and the newest tw-sync's main (0.26.10.28.2, R4), so a refusal is tried again once one
# changes; round.sh's refusals and queue.sh's count of the steps waiting read the one key
# PD §5: and the registry's lines, so a step refused for a lane no DevAgent holds is judged again when the registry changes (none: the key as before)
# EC-4.4 (ECOSYSTEM): and the hub's main as last seen (.vid/hub/seen's `main` line), so a refusal waiting on the hub is judged again once it
# moves (none: the key as before)
rkey() { { plan_block; cat .vid/tw/handed 2>/dev/null; sed -n 's/^sync main=\([^ ]*\) .*/\1/p' .vid/tw/log 2>/dev/null | tail -n 1; grep '^devagent:' .vid/tw/settings 2>/dev/null || :
  awk -F'\t' '$1 == "main" { print "hub " $2; exit }' .vid/hub/seen 2>/dev/null || :; } | cksum | tr -d ' '; }
# econ (ECOSYSTEM EC-3.1): the project is in an ecosystem — ARCHITECTURE.md holds a ```vid-ecosystem block, or .vid/ecosystem stands; with
# neither the round runs no ecosystem.sh and makes no call on the hub. ecout (EC-4.4): STAGES.md holds an `outside:` line; with none no
# step waits on the hub and ecosystem.sh status is never asked
econ() { [ -f .vid/ecosystem ] || grep -q '^```vid-ecosystem[[:space:]]*$' ARCHITECTURE.md 2>/dev/null; }
ecout() { grep -qE '^[[:space:]]*outside:' STAGES.md 2>/dev/null; }
# stkey (low-1, R3): the stage key, for a start refused for its stage, which waits for its stage and never for main: the plan block, the handed
# record's candidate, staged and setup-hold lines without their labels (FB-8 E1), the six files of planner.sh's hash and RUN-STATE's stage: and
# held-after: lines, all the stage admission reads
stkey() { { plan_block; grep -E '^(candidate|staged|setup-hold)[[:space:]]' .vid/tw/handed 2>/dev/null | sed 's/[[:space:]]*|[[:space:]]*stand-in.*$//'; for f in PRD.md INVENTORY.md STAGES.md GRADING-CHECKLIST.md ARCHITECTURE.md PLAN.md; do printf '== %s\n' "$f"; cat "$f" 2>/dev/null; done
  grep -E '^(stage|held-after):' .vid/RUN-STATE.md 2>/dev/null; } | cksum | tr -d ' '; }
# RNG: the awk function rng(<id or range>), its ids space-separated: <P>-<a>..<P>-<b> written out at a's width, as the plan reads it; prepended to an awk program
RNG='function rng(y,   a, b, p, lo, hi, w, k, r) { if (y !~ /\.\./) return y; a = y; sub(/\.\..*/, "", a); b = y; sub(/.*\.\./, "", b); p = a; sub(/-[0-9]+$/, "", p)
  lo = a; sub(/^.*-/, "", lo); hi = b; sub(/^.*-/, "", hi); w = length(lo); r = ""; for (k = lo + 0; k <= hi + 0; k++) r = r (r == "" ? "" : " ") sprintf("%s-%0" w "d", p, k); return r }'
# PROF (0.26.11.1.2, R7): the word check, awk functions prepended to a program, the one list: profw(<word>), a word of the list; prof(<line>),
# its first such word, lower case, or ""; profx(<line>), the line with each such word (a run of letters, digits and _) written "(a word)", every other
# character as it was. The writer refuses or blanks by it; the spec export (github.sh exptree) blanks by it and refuses nothing
PROF='function profw(w) { return tolower(w) ~ /^(f+u+c+k[a-z0-9_]*|shit[a-z0-9_]*|bullshit[a-z0-9_]*|damn[a-z0-9_]*|goddam[a-z0-9_]*|crap[a-z0-9_]*|bitch[a-z0-9_]*|bastard[a-z0-9_]*|asshole[a-z0-9_]*|arsehole[a-z0-9_]*|piss[a-z0-9_]*|cunt[a-z0-9_]*|dick(head)?s?|wtf|motherf[a-z0-9_]*|bloody|bollocks)$/ }
  function prof(l,   n, w, i) { n = split(tolower(l), w, /[^a-z0-9_]+/); for (i = 1; i <= n; i++) if (profw(w[i])) return w[i]; return "" }
  function profx(l,   r, w) { r = ""; while (match(l, /[A-Za-z0-9_]+/)) { w = substr(l, RSTART, RLENGTH); r = r substr(l, 1, RSTART - 1) (profw(w) ? "(a word)" : w); l = substr(l, RSTART + RLENGTH) } return r l }'
# FKN (GM-2 T3): an issue form's placeholders, each a whole line of its body, every one of them its title line may hold too (FP-P1
# F-38: {scope}, the first module of the step's modules: in the plan, as the writer reads the step); TFX: two its title line alone may
# hold, {name:lower} ({name} in lower case) and {scope:last} ({scope}'s text after its last /), an unknown placeholder in a body
FKN=' {name} {step} {stage} {lane} {scope} {requirements} {tests} {tests:row} {tests:rule} {tests:difference} {tests:hostility} {tests:seam} {blocked-by} {not-yet-ticketed} {fakes} {parent} {full-ticket} '
TFX=' {name:lower} {scope:last} '
# titlefill <values file>: the form's title line on stdin, `# ` left out, each placeholder filled from the values (`<placeholder>\t<its
# filling>` a line, as github.sh's formfill writes them), the title-only fills made from {name} and {scope}: the one title fill, the
# post's (formfill) and the setup's and ratification's check (planner.sh). A placeholder no title may hold: one line on stderr, exit 1
titlefill() { sed -n '1{s/^#[[:space:]]*//;p;}' | awk -v V="$1" -v K="$FKN$TFX" 'BEGIN { FS = "\t"; while ((getline l < V) > 0) { split(l, a, "\t"); X[a[1]] = substr(l, length(a[1]) + 2) } FS = " "
      s = X["{scope}"]; sub(/.*\//, "", s); X["{scope:last}"] = s; X["{name:lower}"] = tolower(X["{name}"]) }
    { o = ""; s = $0; while (match(s, /\{[a-z][a-z:-]*\}/)) { p = substr(s, RSTART, RLENGTH); if (!index(K, " " p " ")) { print "an unknown placeholder " p " in its title line" > "/dev/stderr"; exit 1 } o = o substr(s, 1, RSTART - 1) X[p]; s = substr(s, RSTART + RLENGTH) } print o s }'; }
# BLKL (FB-5 B1.1): the awk function blkl(<an issue's labels, comma-joined>, <the labels' prefix>), those of them that say a question stops it: the
# prefix's `blocked`, and any label that ends `:blocked`, comma-joined, "" with none; prepended to an awk program, the one reading of it in both
# modes. blkl <labels> <prefix>, the same from the shell
BLKL='function blkl(s, px,   a, i, n, r) { n = split(s, a, ","); r = ""; for (i = 1; i <= n; i++) if (a[i] == px "blocked" || a[i] ~ /:blocked$/) r = r (r == "" ? "" : ",") a[i]; return r }'
blkl() { printf '%s\n' "$1" | awk -v px="$2" "$BLKL"'{ print blkl($0, px) }'; }
# ASKF (FB-5 B1.3): the awk function askd(<the first lines of an issue's or a pull request's comments, as the read holds them>): AK its newest `vid:
# decide <7 to 40 characters of a commit>`, a CR at the line's end dropped (@tsv writes it as two characters), AKD 1 when a `vid: decision
# <it…>` follows; 0 with no ask. The one reading of an ask
ASKF='function askd(h,   c, n, i, y, k) { n = split(h, c, "\001"); AK = ""; AKD = 0; k = 0
    for (i = 1; i <= n; i++) { y = c[i]; if (y !~ /^vid: decide [0-9a-f]/) continue; sub(/(\\r|\r|[ \t])*$/, "", y); sub(/^vid: decide /, "", y); if (y ~ /^[0-9a-f]+$/ && length(y) >= 7 && length(y) <= 40) { AK = y; k = i } }
    if (AK == "") return 0; for (i = k + 1; i <= n; i++) if (index(c[i], "vid: decision " AK) == 1) AKD = 1; return 1 }'
# QUESF (FP-P3 R6): the awk function isq(<a comment's first line, as the read holds it>), 1 when the comment is a question, the one test of
# it: after leading spaces and the marks #, *, _ and >, the line begins `Question` or `Questions`, in any case, and then anything but a
# letter; or two capitals, a colon, a space and `question`, in any case. A line beginning `RM: ` (ViD's answer) is never one. Prepended to
# an awk program; watch.sh reads this line from the lib.sh beside it, so it stays one line with no single quote
QUESF='function isq(x,   y) { if (x ~ /^RM: /) return 0; y = x; sub(/^[ \t#*_>]+/, "", y); if (y ~ /^RM: /) return 0; if (tolower(y) ~ /^questions?([^a-z]|$)/) return 1; return (y ~ /^[A-Z][A-Z]: / && tolower(substr(y, 5)) ~ /^question/) ? 1 : 0 }'
# askall_ <read> (GM-4 E1, FB-5 B1.4, GitHub manual): the newest ask of each place a ticket is asked at, `<n> TAB <its commit, as it is asked> TAB <- or
# the pull request> TAB <1 answered, or 0> TAB <- or its head>`: the issue of a published ticket not withdrawn, and each pull request whose
# ticket line is such a ticket, an open one, or a merged one this read is the first to show (in neither unit-merges nor merged-prs) or that
# stands in pr-asks; an ask that begins its head is that head, full; and an ask of pr-asks at the head unit-merges has of its pull request, no
# decision posted there, though the read's list of merged ones shows it no more. tasks_ <read>: those owed an answer, a pull request's at its head
# alone, `<n> TAB <commit> TAB <- or the pull request>`
askall_() { [ -f "$1" ] || return 0; awk -F'\t' "$ASKF"'BEGIN { OFS = "\t"; while ((getline l < ".vid/tw/log") > 0) { split(l, x, " "); if (x[1] == "published") P[x[2]] = 1; else if (x[1] == "withdrawn") delete P[x[2]] }
      while ((getline l < ".vid/decide/merged-prs") > 0) M[l] = 1; while ((getline l < ".vid/decide/unit-merges") > 0) { split(l, x, "\t"); M[x[1]] = 1 } while ((getline l < ".vid/decide/pr-asks") > 0) { split(l, x, "\t"); delete M[x[1]] } }
    $1 == "issue" && ($2 in P) { if (askd($4)) print $2, AK, "-", AKD, "-"; next }
    ($1 == "open" || ($1 == "merged" && !($2 in M))) && ($3 in P) { if (askd($1 == "open" ? $10 : $6)) print $3, (index($4, AK) == 1 ? $4 : AK), $2, AKD, $4 }
    $1 == "open" || $1 == "merged" { SN[$2] = 1 }
    END { close(".vid/decide/unit-merges"); while ((getline l < ".vid/decide/unit-merges") > 0) { split(l, x, "\t"); UH[x[1]] = x[3] } close(".vid/decide/pr-asks"); while ((getline l < ".vid/decide/pr-asks") > 0) { split(l, x, "\t"); if ((x[1] in SN) || !(x[2] in P) || UH[x[1]] != x[3]) continue
        f = ".vid/decide/posted-step-" x[2] "-" substr(x[3], 1, 12); if ((getline y < f) >= 0) { close(f); continue } print x[2], x[3], x[1], 0, x[3] } }' "$1"; }
tasks_() { askall_ "$1" | awk -F'\t' '$4 == 0 && ($3 == "-" || $2 == $5) { print $1 "\t" $2 "\t" $3 }'; }
# FIX-BATCH-T2 (F-34): uasks_ <read> (GitHub manual), each piece's pull request (FB-5 B1.5: its ticket line names no published ticket)
# asking `vid: decide` at its head: `<p> TAB <its ticket line's number or -> TAB <head12> TAB <1 when a vid: decision of the ask
# follows it, else 0>`. The one reading, for round.sh's uask_ (once a head) and next.sh's lines (own work off)
uasks_() { [ -f "$1" ] || return 0; awk -F'\t' "$ASKF"'BEGIN { while ((getline l < ".vid/tw/log") > 0) { split(l, x, " "); if (x[1] == "published") P[x[2]] = 1; else if (x[1] == "withdrawn") delete P[x[2]] } }
    $1 == "open" && !($3 in P) && askd($10) && index($4, AK) == 1 { print $2 "\t" $3 "\t" substr($4, 1, 12) "\t" AKD }' "$1"; }
# FB-6 A1: gclosed <n>, the call's read holds ticket n as closed on GitHub; CLOSEDL, the last line of a `not yet` posted on such a ticket
gclosed() { awk -F'\t' -v n="$1" '$1 == "ticket" && $2 == n && $3 == "CLOSED" { f = 1 } END { exit !f }' .vid/round/read 2>/dev/null; }
# gclosedl: those tickets, for the readers that count open tickets (FB-6 A1.2: an `issue` line does not make one open)
gclosedl() { awk -F'\t' '$1 == "ticket" && $3 == "CLOSED" { printf " %s", $2 } END { print " " }' .vid/round/read 2>/dev/null || echo ' '; }
CLOSEDL='this ticket is closed on GitHub and not accepted: ask again here'
# FB-6 A2.1: hitf, the awk functions a test's name is matched to an id by, one text for every reader: norm(s), `-`, `_` and `.` one character; hit(<a
# normed name>, <id>), the id in it with neither a letter nor a digit right before or after. In GitHub manual the id's first dash may be left out (ROW012)
hitf() { printf '%s\n' 'function norm(s) { gsub(/[-_.]/, "-", s); return s }
  function hit1(n, id,   o, p, a, b, s) { o = 1
    while ((p = index(substr(n, o), id)) > 0) { a = o + p - 1; b = (a > 1) ? substr(n, a - 1, 1) : ""; s = substr(n, a + length(id), 1); if (b !~ /[A-Za-z0-9]/ && s !~ /[A-Za-z0-9]/) return 1; o = a + 1 } return 0 }'
  if manual; then printf '%s\n' '  function hit(n, id,   x) { x = id = norm(id); return (hit1(n, id) || (sub(/-/, "", x) && hit1(n, x))) ? 1 : 0 }'
  else printf '%s\n' '  function hit(n, id) { return hit1(n, norm(id)) }'; fi; }
# epoch <UTC ISO time>: its seconds, BSD's date or GNU's, else 0
epoch() { date -u -j -f '%Y-%m-%dT%H:%M:%SZ' "$1" +%s 2>/dev/null || date -u -d "$1" +%s 2>/dev/null || echo 0; }
# stamp, now: the UTC time, ISO
stamp() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
now() { stamp; }
# prog on|now|stop|parts|done [<words>…] (FB-3 D2): the progress of a long call, beside the chat (checks/face.sh wait …); it prints
# nothing and never fails the call
prog() { sh "$HERE/face.sh" wait "$@" > /dev/null 2>&1 || :; }
# took add <what> <seconds> | last <what> | say <what> <count> [<what> <count>]… (BL-B1 R7): the one reader and writer of .vid/tw/took,
# `<what>\t<seconds>\t<at>` a line, one per run of a slow command: analysis and own (the re-plan's proposal), amend (one ticket's post,
# its call's preparation shared out among its tickets), publish (one new ticket). add appends a line; last prints the newest seconds of
# <what>, nothing when none; say prints the line a slow command prints before it starts, for <count> of each <what>: `expected: about
# <m> min (the last one took <s> s)`, m the newest seconds times the counts in whole minutes, at least 1 (two kinds: `(the last <what>
# took <s> s, …)`), `expected: no earlier one to go by` while a kind counted has no line, and nothing when every count is 0. Never fails
took() { _tk=$1; shift; case $_tk in
  add) mkdir -p .vid/tw 2> /dev/null && printf '%s\t%s\t%s\n' "$1" "$2" "$(stamp)" >> .vid/tw/took 2> /dev/null || : ;;
  last) awk -F'\t' -v w="$1" '$1 == w && $2 ~ /^[0-9]+$/ { s = $2 } END { if (s != "") print s }' .vid/tw/took 2> /dev/null || : ;;
  say) _tt=0; _tn=0; _tw=''; _tx=''; _tm=''; while [ $# -ge 2 ]; do case $2 in ''|*[!0-9]*) shift 2; continue ;; esac; [ "$2" -gt 0 ] || { shift 2; continue; }
      _ts=$(took last "$1"); _tn=$((_tn + 1)); if [ -z "$_ts" ]; then _tx=1; else _tt=$((_tt + _ts * $2)); _tw="$_tw${_tw:+, }the last $1 took $_ts s"; _to="the last one took $_ts s"; fi; shift 2; done
    [ "$_tn" -gt 0 ] || return 0; if [ -n "$_tx" ]; then echo 'expected: no earlier one to go by'; return 0; fi
    _tm=$(( (_tt + 59) / 60 )); [ "$_tm" -ge 1 ] || _tm=1; if [ "$_tn" = 1 ]; then echo "expected: about $_tm min ($_to)"; else echo "expected: about $_tm min ($_tw)"; fi ;;
  esac; }
# pneed <what it needs> (FB-3 D2): a call's running part stopped, where the call named its parts; with none named, nothing is written
pneed() { ! grep -q "^part$(printf '\t')" .vid/face/wait 2> /dev/null || prog stop "$1"; }
# notowner (0.26.10.29.5, DP-1 R4): the answers not given by the owner, `<when>\t<key>\t<value>\t<words>\t<by>` a line, from two records
# with no overlap: the queue's answers (.vid/decide/queue/answers) whose by is not owner, its held rows apart (their rulings are the
# record) and control:hold apart (the hold's second record of one continue); and each held-row ruling (.vid/decide/rulings) whose who
# is not owner, decide (a later head's undo) or SP (a landing's reset), keyed held:<row>, its words the ruling's word and words. A line
# with no who is the owner's, the default. The stage facts (close.sh), the completion report (end.sh) and the status (queue.sh) read
# this one set
notowner() { { sed 's/^/A	/' .vid/decide/queue/answers 2>/dev/null; sed 's/^/R	/' .vid/decide/rulings 2>/dev/null; } | awk -F'\t' 'BEGIN { OFS = "\t" }
    $1 == "A" && $6 != "" && $6 != "owner" && $3 !~ /^held:/ && $3 != "control:hold" { print $2, $3, $4, $5, $6 }
    $1 == "R" && $6 != "" && $6 !~ /^(owner|decide|SP)$/ { print $2, "held:" $3, $4, ($5 == "" ? $4 : $4 ": " $5), $6 }'; }
# lread <file> planner|stages <args…> (0.26.11.1.2, R6): `sh "$HERE/<planner|stages>.sh" <args…>`, the plan's rows or the stage scope,
# into <file> whole. A failed read is never an empty list: it prints `ViD <script>: refused — the plan's rows cannot be read (checks/planner.sh
# rows): <its first error line>` (the stage scope's alike) and returns 1. mustread: the same, then the script stops, exit 1, from inside a $(…)
# or a pipe too: its USR1 reaches the script's own shell, whose trap exits 1 (a subshell's exit alone would leave the script going on)
lread() { _lf=$1; _lx=$2; shift 2; if sh "$HERE/$_lx.sh" "$@" > "$_lf" 2> "$_lf.err"; then rm -f "$_lf.err"; return 0; fi
  case $_lx in planner) _lw="the plan's rows" ;; *) _lw='the stage scope' ;; esac; _le=$(grep -v '^[[:space:]]*$' "$_lf.err" 2>/dev/null | head -n 1)
  _la=$(printf ' %s' "$@"); echo "ViD $(basename "$0" .sh): refused — $_lw cannot be read (checks/$_lx.sh$_la): ${_le:-it failed with no message}" >&2; rm -f "$_lf" "$_lf.err"; return 1; }
mustread() { lread "$@" || { kill -s USR1 $$ 2>/dev/null; exit 1; }; }
trap 'exit 1' USR1
# ev <event line>: through the event.sh beside this file, at the run's home; a failure of event.sh is reported, never written past (9.3 R1, M1)
ev() { sh "$HERE/event.sh" "$1" > /dev/null || echo "ViD: the event was not recorded, event.sh failed: $1" >&2; }
# The lock (9.3 R4, M4): a folder naming its holder in one file, h, written whole and renamed in: `<pid> <start>`, its start as DevAgent's run.sh
# stamp writes one (/proc where it is: boot id and ticks, Git Bash seconds; else ps), so a reader never takes one holder's pid with another's start. A
# holder that is gone, or whose pid another process now has, is no holder: its lock is taken over by one waiter at a time (<folder>.steal), which reads
# h again before it removes anything. A live holder's lock is never taken: lock_take waits for it
# Stated limit (K-1): a clearer killed inside its guard leaves one moment with no release; portable shell has no atomic compare-and-remove to close it
pstamp() { if [ -r "/proc/$1/stat" ]; then _t=$(sed 's/^.*) //' "/proc/$1/stat" | cut -d' ' -f20); case $(uname -s) in MINGW*|MSYS*|CYGWIN*) _b=$(sed -n 's/^btime //p' /proc/stat 2>/dev/null); echo $((${_b:-0} + _t / $(getconf CLK_TCK))) ;; *) echo "$(cat /proc/sys/kernel/random/boot_id 2>/dev/null):$_t" ;; esac; else LC_ALL=C TZ=UTC0 ps -o lstart= -p "$1" 2>/dev/null; fi; }   # one locale and one time zone for every reader
# palive <pid> <start>: it lives and is the process that start names (under Git Bash, within the second the two round to)
palive() { kill -0 "$1" 2>/dev/null || return 1; _s=$(pstamp "$1"); [ -n "$_s" ] || return 1; [ "$_s" = "$2" ] && return 0
  case $(uname -s) in MINGW*|MSYS*|CYGWIN*) case $2$_s in *[!0-9-]*) return 1 ;; esac; [ $((_s - $2)) -ge -1 ] && [ $((_s - $2)) -le 1 ] ;; *) return 1 ;; esac; }
# FB-5 C2: pubwords <read>, what stands on each of the read's publish pull requests, `<n> TAB <words>`, GitHub's state alone deciding: a
# standing request for changes first, then an approval, then a comment since the last push or answer, else an approval waited for; then
# what others said since, newest first
pubwords() { awk -F'\t' 'function j(s, x) { return s == "" ? x : s "; " x }
  $1 != "publish" { next } !($2 in K) { K[$2] = 1; O[++k] = $2 } $3 == "unread" { U[$2] = 1 }
  $3 == "state" && $5 == "CHANGES_REQUESTED" && $7 == "after" { A[$2] = j(A[$2], $4 " asks for changes") }
  $3 == "state" && $5 == "CHANGES_REQUESTED" && $7 != "after" { B[$2] = j(B[$2], "changed since " $4 " asked; waits for them to look again") }
  $3 == "state" && $5 == "APPROVED" { P[$2] = j(P[$2], $4 " approved") }
  $3 == "said" { if (!(($2, $4) in G)) { G[$2, $4] = 1; C[$2] = j(C[$2], $4 " commented") } S[$2] = S[$2] " · " $4 ", " $5 ": " ($6 == "" ? "(no words of its own)" : $6) }
  END { for (i = 1; i <= k; i++) { n = O[i]; w = A[n]; if (B[n] != "") w = j(w, B[n]); if (w == "") w = P[n]; if (w == "") w = C[n]; if (w == "") w = "waits for an approval"
    print n "\t" ((n in U) ? "its reviews could not be read" : w S[n]) } }' "$1" 2>/dev/null; }
lage() { [ -n "$(find "$1" -prune -mmin +1 2>/dev/null)" ]; }
# lheld <folder>: a live holder holds it, or one is still naming itself (a lock younger than a minute with no h yet)
lheld() { [ -d "$1" ] || return 1; _hl=$(cat "$1/h" 2>/dev/null || true); if [ -n "${_hl#* }" ] && [ "${_hl#* }" != "$_hl" ]; then palive "${_hl%% *}" "${_hl#* }"; else ! lage "$1"; fi; }   # a start not read is no start: held a minute
# lclear <folder>: under its guard, <folder>.steal, which names its clearer as a lock names its holder and is removed only once that clearer is gone
# (never for its age alone), renamed first so no fresh guard goes; a lock gone or renamed meanwhile is no dead one
lclear() { if mkdir "$1.steal" 2>/dev/null; then echo "$$ $(pstamp $$)" > "$1.steal/h" 2>/dev/null; _h0=$(cat "$1/h" 2>/dev/null || true)
    if [ -d "$1" ] && ! lheld "$1" && [ "$(cat "$1/h" 2>/dev/null || true)" = "$_h0" ]; then rm -rf "$1"; fi; rm -rf "$1.steal"
  elif ! lheld "$1.steal" && mv "$1.steal" "$1.steal.$$" 2>/dev/null; then rm -rf "$1.steal.$$"; fi; }
# lock_take <folder> [<seconds>]: 0 once held; 1 when a live holder keeps it past the seconds (60)
lock_take() { _l=$1; _w=${2:-60}; _n=0; while :; do
    if mkdir "$_l" 2>/dev/null; then { echo "$$ $(pstamp $$)" > "$_l/.h.$$" && mv -f "$_l/.h.$$" "$_l/h"; } 2>/dev/null && [ "$(cut -d' ' -f1 "$_l/h" 2>/dev/null)" = "$$" ] && return 0; continue; fi
    [ ! -d "$_l" ] || lheld "$_l" || { lclear "$_l"; [ -d "$_l" ] || continue; }; [ "$_n" -lt "$_w" ] || return 1; sleep 1; _n=$((_n + 1)); done; }   # a lock not cleared waits, counted
# lock_free <folder>: its holder's alone
lock_free() { [ "$(cut -d' ' -f1 "$1/h" 2>/dev/null)" != "$$" ] || rm -rf "$1"; }
# rs_edit <command> [<arg>…] (9.3 R2, M2): the run record's one writer on the ticket side. Under its lock (.vid/run-state.lock), the command reads the
# current .vid/RUN-STATE.md on stdin and prints it as it should be; written through put when it succeeded, printed something and changed. Each writer
# reads the record inside the lock, so two at once each get their change in and neither is lost
rs_edit() { _rl=.vid/run-state.lock; lock_take "$_rl" 60 || { echo "ViD: the run record's lock is held by a live process ($(cut -d' ' -f1 "$_rl/h" 2>/dev/null)); RUN-STATE.md not written" >&2; return 1; }
  _rt=.vid/.rs.$$; _rr=1; if "$@" < .vid/RUN-STATE.md > "$_rt" && [ -s "$_rt" ]; then _rr=0; cmp -s "$_rt" .vid/RUN-STATE.md || put .vid/RUN-STATE.md < "$_rt" || _rr=1; fi
  rm -f "$_rt"; lock_free "$_rl"; return $_rr; }
# PD §0, §2.1, §5, §9.1 (PARALLEL-DEVAGENTS): the DevAgents' names, the registry and the lanes, one reading for every ticket script.
# dtoken <name>: the name's token, lower-cased, every character not a letter, a digit or - turned into -, at most 40 characters; non-zero
# and nothing printed when it is empty or holds no letter or digit (a token of dashes alone would read as `-`, no one's). Under LC_ALL=C (PD §0), so the token is the same on every machine: each byte of a letter outside
# a-z is one -. dm.sh keeps its own, alike
dtoken() { _dt=$(printf %s "$1" | LC_ALL=C tr 'A-Z' 'a-z' | LC_ALL=C sed 's/[^a-z0-9-]/-/g' | LC_ALL=C cut -c1-40); case $_dt in *[a-z0-9]*) ;; *) return 1 ;; esac; printf '%s\n' "$_dt"; }
# LANEF: the awk functions of the lanes, prepended to a program that calls lteam(<a team: line>) for each of the settings' team: lines and then
# lend() once: lalias(<lane>) reads <team> and <team>-1 as one lane, <team> for a team of one, <team>-1 for a larger one, any other lane
# lower-cased as it is; LN[] the setup's lanes, LO[1..nl] in the settings' order, the default team devagent of one when no team: line is written
LANEF='function ltrim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function lteam(l,   a, nm, p, k, x) { split(substr(l, 6), a, "|"); nm = tolower(ltrim(a[1])); p = ltrim(a[4]); LT++; if (nm == "" || (nm in LP) || p !~ /^[1-9][0-9]*$/) return
    LP[nm] = p + 0; for (k = 1; k <= LP[nm]; k++) { x = (LP[nm] == 1 ? nm : nm "-" k); LN[x] = 1; LO[++nl] = x } }
  function lend() { if (!LT) { LP["devagent"] = 1; LN["devagent"] = 1; LO[1] = "devagent"; nl = 1 } }
  function lalias(x,   b) { x = tolower(ltrim(x)); b = x; if (b ~ /-1$/) b = substr(b, 1, length(b) - 2); if (b in LP) return LP[b] == 1 ? b : b "-1"; return x }'
# lanealias <lane> (PD §9.1): the lane as every comparison reads it, so a team that grows from one to two renames no lane
lanealias() { { cat .vid/tw/settings 2>/dev/null || :; } | awk -v x="$1" "$LANEF"'/^team:/ { lteam($0) } END { lend(); print lalias(x) }'; }
# devagents (PD §2.1): the registry, the settings' devagent: lines, one tab-separated line a DevAgent in the owner's order: name, token,
# lanes (space-separated, each as lanealias reads it, - for none), stage (1 or 0), engineer, model, time-limit, agent-time-limit,
# agent-turn-limit, deploy; an empty field -, the limits 86400, 10800 and 500 when not given. Nothing with no registry
devagents() { { cat .vid/tw/settings 2>/dev/null || :; } | awk -F'|' "$LANEF"'
    function d(v, x) { return v == "" ? (x == "" ? "-" : x) : v }
    /^team:/ { lteam($0); next } /^devagent:/ { D[++nd] = substr($0, 10) }
    END { lend(); for (i = 1; i <= nd; i++) { n = split(D[i], a, "|"); for (j in K) delete K[j]; st = 0
        for (j = 2; j <= n; j++) { f = ltrim(a[j]); if (f == "stage") st = 1; else if (match(f, /^[a-z-]+:/)) K[substr(f, 1, RLENGTH - 1)] = ltrim(substr(f, RLENGTH + 1)) }
        m = split(K["lanes"], b, /[ \t]+/); ls = ""; for (j = 1; j <= m; j++) if (b[j] != "" && b[j] != "-") ls = ls (ls == "" ? "" : " ") lalias(b[j])
        printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n", d(ltrim(a[1])), d(ls), st, d(K["engineer"]), d(K["model"]), d(K["time-limit"], 86400),
          d(K["agent-time-limit"], 10800), d(K["agent-turn-limit"], 500), d(K["deploy"]) } }' |
  while IFS="$(printf '\t')" read -r _dn _dr; do printf '%s\t%s\t%s\n' "$_dn" "$(dtoken "$_dn" || echo -)" "$_dr"; done; }
# steplane <step> (PD §5): the step's lane in the plan block, as lanealias reads it; a step that names none (or -) is in the setup's one lane
# when it has one, else -; nothing for a step the block does not hold
steplane() { { cat .vid/tw/settings 2>/dev/null || :; printf '\001\n'; plan_block; } | awk -v s="$1" "$LANEF"'
    $0 == "\001" { b = 1; lend(); next } !b { if (/^team:/) lteam($0); next }
    /^step[ \t]/ { id = $0; sub(/^step[ \t]+/, "", id); sub(/[ \t]*\|.*/, "", id); if (id != s) next; n = split($0, a, "|"); ln = ""
      for (i = 2; i <= n; i++) { f = ltrim(a[i]); if (f ~ /^lane:/) ln = ltrim(substr(f, 6)) }
      if (ln == "" || ln == "-") { if (nl == 1) for (x in LN) ln = x; else ln = "-" } else ln = lalias(ln); print ln; exit }'; }
# ---- The kept results (BL2-2 R1, R2, R5, R6) ----
# A part of a read (each script's header names the parts it keeps and the read lines each selects) is worked out once and kept in
# the project's git folder, <git dir>/vid-cache/<part>/<entry>/<key>/, outside .vid/: never saved (github.sh state-save copies a
# fixed list of .vid/ names, its bundle refs alone), and no read writes under .vid/. Keeping is on in GitHub manual alone, and only
# beneath a read entry: next.sh triggers, pending, changes and differ, replan.sh ready and plan.sh warnings, each calling keepstart.
# keepstart: the outermost read entry of a process tree, at the top of a git repository in GitHub manual, works out the code key
#   (VIDK_CODE) and the base (VIDK_BASE) once, names the kept folder (VIDK_DIR) and the top it holds for (VIDK_TOP), and exports
#   them to every script beneath it; with a base passed down it does nothing, and with VIDK_OFF set (replan.sh apply, a write path)
#   neither. Any other entry neither reuses nor keeps and passes no base on, so a read entry it starts after a write works out its
#   own base and sees the write. A part asked in another folder (a scratch copy of the spec) is worked out there, never kept.
#   A base that cannot be worked out says nothing and sets VIDK_OFF, so keeping is off beneath it, as on a write path
# The code key: every file under checks/ beside this one, the self-test's cases and fixtures apart, by name and content, worked out
#   by the first script of a run and passed down, never read from a file: another ViD, or any change to a script, changes every key
# The base, by content: the mode, HEAD, the index's entries, each tracked file the working tree changes, each untracked file outside
#   .vid/ (a symlink by its target, a nested repository or linked worktree by its HEAD), and every file under .vid/, each clone there (a folder holding HEAD, objects/ and refs/) by its refs; read with
#   GIT_OPTIONAL_LOCKS=0 and through git status, never git diff (which writes the index it refreshes), so the read writes no
#   index. Less the exceptions, KEEPX, each with the search that shows it:
#   - the files a call writes every time, found by comparing .vid/ between two calls on a made-up project that change nothing but
#     GitHub. Two are read by kept parts, each of which selects its lines into its own key (ksel): .vid/round/read, whether it is
#     there and, for a ticket's part, every line naming the ticket in a field of its own (`grep -n round/read checks/writer.sh
#     checks/next.sh`: writer.sh's prn and mgd read lines whose third field is the ticket, next.sh's chg1 its unread and body lines,
#     and the rest is next.sh's whole-plan pass, never kept); and .vid/metrics-events, every part its plan-change and step-start
#     lines (`grep -n metrics-events checks/planner.sh checks/writer.sh checks/stages.sh`: model, load, started and chgs read those
#     kinds alone; writer.sh's gate reads publish-approved, and gate is in no kept part; stages.sh's scope reads none). The rest
#     no kept part reads: `grep -n -e face/ -e pages/ -e decide/queue -e read.prev -e round/rd -e connect-stage -e lock-at -e
#     lock-session -e state-at -e next/lines -e hooks-off -e team-plan checks/next.sh checks/planner.sh checks/writer.sh checks/inventory.sh
#     checks/prd.sh checks/stages.sh` finds them only in comments and in next.sh's tiers_, which is never kept
#   - the lock folders (*.lock, *.lock.steal), held while a call runs
#   - the owner's questions in .vid/RUN-STATE.md, its `questions:` line and its `## Open product questions` section (to the next
#     `## ` heading), which queue.sh rewrites at a call whose raise adds or restates a question: the base reads RUN-STATE.md less
#     them (krs). No kept part reads them: `grep -n -e 'Open product questions' -e 'questions:' checks/next.sh checks/planner.sh
#     checks/writer.sh checks/inventory.sh checks/prd.sh checks/stages.sh` finds none, and planner.sh's prose, which reads to the
#     file's end, is read by its plan page alone (`grep -n prose checks/planner.sh`), never kept
#   - the variables that change nothing a kept part prints, left out of every key: VID_CALLER (its effect is the mode, in the
#     base: `grep -n VID_CALLER checks/lib.sh`, manual alone), VID_NEXT_NOREADY (`grep -n VID_NEXT_NOREADY checks/next.sh`: read
#     only by triggers_, the whole-plan pass) and the panel's VID_PROG_* (`grep -n VID_PROG checks/*.sh`: github.sh's posts alone)
# An exception wrongly made is a wrong result reused, a file wrongly kept in the base only a part worked out again: the default is
# the base
KEEPX='^\.vid/(round/(read|read\.prev|rd)|metrics-events|connect-stage|lock-at|lock-session|state-at|next/lines|next/hooks-off|tw/team-plan-body)$|^\.vid/(face|pages|decide/queue)/|\.lock(\.steal)?(/|$)|^\.vid/RUN-STATE\.md$'
# krs: .vid/RUN-STATE.md less the owner's questions (above), the blank lines just before its questions' section with them
krs() { awk '/^## / { q = ($0 ~ /^## Open product questions[ \t]*$/) } q || /^questions:/ { b = ""; next } /^[ \t]*$/ { b = b $0 "\n"; next }
  { printf "%s", b; b = ""; print } END { printf "%s", b }' .vid/RUN-STATE.md; }
# kdir: the kept folder, <git dir>/vid-cache, made when missing; fails outside a git repository
kdir() { _kg=$(git rev-parse --git-dir 2>/dev/null) && _kg=$(cd "$_kg" && pwd -P) && mkdir -p "$_kg/vid-cache" 2>/dev/null && printf '%s\n' "$_kg/vid-cache"; }
# kcode <scratch folder>: the code key
kcode() { _kh=$(cd "$HERE" && pwd -P) && ( cd "$_kh" && find . -type f ! -path './selftest/cases/*' ! -path './selftest/fixtures/*' | LC_ALL=C sort ) > "$1/c" &&
  awk -v h="$_kh" '{ print h substr($0, 2) }' "$1/c" | git hash-object --stdin-paths > "$1/ch" && paste "$1/c" "$1/ch" | git hash-object --stdin; }   # whole paths: git reads a relative one from its top
# kbase <scratch folder>: the base, run at the repository's top
kbase() { _kb=$1; { echo 'mode manual'; echo "head $(git rev-parse -q --verify HEAD 2>/dev/null || echo none)"
    GIT_OPTIONAL_LOCKS=0 git status --porcelain -z --no-renames --untracked-files=no > "$_kb/s" || return 1
    GIT_OPTIONAL_LOCKS=0 git ls-files -s -z | tr '\000' '\n'; tr '\000' '\n' < "$_kb/s" | awk 'substr($0, 2, 1) == "D" { print "gone " substr($0, 4) }'; } > "$_kb/b" || return 1
  find .vid -name objects -prune -o -type f -name HEAD -print 2>/dev/null | while IFS= read -r _kh; do _kh=${_kh%/HEAD}; [ ! -d "$_kh/objects" ] || [ ! -d "$_kh/refs" ] || printf '%s\n' "$_kh"; done > "$_kb/g"
  set -- .vid; while IFS= read -r _kh; do set -- "$@" -path "$_kh" -prune -o; done < "$_kb/g"
  { tr '\000' '\n' < "$_kb/s" | awk '{ y = substr($0, 2, 1) } y != " " && y != "D" { print substr($0, 4) }'
    GIT_OPTIONAL_LOCKS=0 git ls-files -o -z -- ':(exclude).vid' | tr '\000' '\n'
    [ ! -d .vid ] || find "$@" -type f -print | LC_ALL=C grep -Ev "$KEEPX"; } | LC_ALL=C sort -u > "$_kb/w"
  # a regular file by its content; a symlink by its target as text, never followed; any other entry git lists (a nested repository
  # or a linked worktree, `sub/`) by its HEAD when it is a repository of its own, else none
  : > "$_kb/wf"; : > "$_kb/wo"
  while IFS= read -r _kh; do _kx=${_kh%/}
    if [ -L "$_kx" ]; then printf 'link %s %s\n' "$_kx" "$(readlink "$_kx" 2>/dev/null || :)" >> "$_kb/wo"
    elif [ -f "$_kx" ]; then printf '%s\n' "$_kh" >> "$_kb/wf"
    else _kq=none; [ ! -e "$_kx/.git" ] || _kq=$(git -C "$_kx" rev-parse -q --verify HEAD 2>/dev/null) || _kq=none
      printf 'entry %s %s\n' "$_kx" "$_kq" >> "$_kb/wo"; fi; done < "$_kb/w"
  if [ -s "$_kb/wf" ]; then git hash-object --stdin-paths < "$_kb/wf" > "$_kb/wh" || return 1; paste "$_kb/wf" "$_kb/wh" >> "$_kb/b"; fi
  cat "$_kb/wo" >> "$_kb/b"
  [ ! -f .vid/RUN-STATE.md ] || { _kq=$(krs | git hash-object --stdin) || return 1; echo "run-state $_kq"; } >> "$_kb/b"
  while IFS= read -r _kh; do echo "clone $_kh"; git --git-dir="$_kh" for-each-ref --format='%(objectname) %(refname)' 2>/dev/null; git --git-dir="$_kh" symbolic-ref -q HEAD 2>/dev/null || :; done < "$_kb/g" >> "$_kb/b"
  git hash-object "$_kb/b"; }
# keepstart: see above
keepstart() { [ -z "${VIDK_BASE:-}" ] && [ -z "${VIDK_OFF:-}" ] || return 0; manual || return 0
  [ "$(git rev-parse --is-inside-work-tree 2>/dev/null)" = true ] && [ -z "$(git rev-parse --show-prefix 2>/dev/null)" ] || return 0
  _kd=$(kdir) || return 0; _kw=$(mktemp -d "$_kd/.b.XXXXXX") || return 0
  # a base that cannot be worked out: nothing of git's said, and keeping off for every entry beneath, which then does not try again
  if _kc=$(kcode "$_kw" 2>/dev/null) && _kb=$(kbase "$_kw" 2>/dev/null); then VIDK_CODE=$_kc; VIDK_BASE=$_kb; VIDK_DIR=$_kd; VIDK_TOP=$(pwd -P); export VIDK_CODE VIDK_BASE VIDK_DIR VIDK_TOP
  else VIDK_OFF=1; export VIDK_OFF; fi
  rm -rf "$_kw"; }
# keepon: keeping is on here, beneath a read entry, at the top it holds for
keepon() { [ -n "${VIDK_BASE:-}" ] && [ -z "${VIDK_OFF:-}" ] && [ "$(pwd -P)" = "${VIDK_TOP:-}" ]; }
# ksel [<ticket>]: the read lines a part selects: every part the events' plan-change and step-start lines; a ticket's part whether
# .vid/round/read is there and every line of it naming the ticket in a field of its own
ksel() { grep -E '^(plan-change|step-start) ' .vid/metrics-events 2>/dev/null || :; [ -n "$1" ] || return 0
  if [ -f .vid/round/read ]; then echo 'read kept'; awk -F'\t' -v n="$1" '{ for (i = 1; i <= NF; i++) if ($i == n) { print; next } }' .vid/round/read; else echo 'no read kept'; fi; }
# knote reused|worked|differed: the part counted in the call's note, while a call is running
knote() { [ ! -f "$VIDK_DIR/call" ] || printf '%s\t%s\t%s\t%s\n' "$1" "$_kp" "$_ks" "$_kk" >> "$VIDK_DIR/call" 2>/dev/null || :; }
# keep [-t <ticket>] <part> <subject> <files> <command> [<arg>…]: the command's result, reused or worked out. The result is what it
# prints (its standard output and standard error), its exit and the files named (in $T) it leaves. With keeping off, the command as
# it is. Reused while the kept result's key is the same, it was worked out less than 24 hours ago and the call is not --full (its
# note's `full` line). Else worked out, in a subshell, and kept only when whole: exit 0, nothing on standard error, no `unread` line,
# no $T/keep-not file left (a part's own word that what it printed is not whole, as writer.sh due1 leaves it);
# a kept result with the same key, older than a day or replaced under --full, is compared with the new one, and a difference is
# named in the call's note and in the kept folder's `differed`. An entry is written whole in a scratch folder and moved into place
keep() { _kn=''; if [ "$1" = -t ]; then _kn=$2; shift 2; fi; _kp=$1; _ks=$2; _kf=$3; shift 3
  keepon || { "$@"; return $?; }
  _kv=$(env | LC_ALL=C grep '^VID_' | LC_ALL=C grep -v -e '^VID_CALLER=' -e '^VID_NEXT_NOREADY=' -e '^VID_PROG_' | LC_ALL=C sort || :)
  _ke=$(printf '%s\n%s\n%s\n%s\n' "$_kp" "$_ks" "$_kn" "$_kv" | git hash-object --stdin) && _kk=$({ printf '%s\n%s\n%s\n' "$VIDK_CODE" "$VIDK_BASE" "$_ke"; ksel "$_kn"; } | git hash-object --stdin) &&
    _kw=$(mktemp -d "$VIDK_DIR/.w.XXXXXX") || { "$@"; return $?; }
  _ky=$VIDK_DIR/$_kp/$_ke; _ko=''; _kfu=''; ! grep -qx full "$VIDK_DIR/call" 2>/dev/null || _kfu=1
  if [ -f "$_ky/$_kk/done" ] && cp -R "$_ky/$_kk" "$_kw/old" 2>/dev/null && [ -f "$_kw/old/done" ]; then _ko=1; fi
  if [ -n "$_ko" ] && [ -z "$_kfu" ] && [ $(( $(date +%s) - $(cat "$_kw/old/at") )) -lt 86400 ]; then
    for _kx in $_kf; do rm -rf "${T:?}/$_kx"; [ ! -e "$_kw/old/f/$_kx" ] || cp -R "$_kw/old/f/$_kx" "$T/$_kx"; done
    cat "$_kw/old/out"; cat "$_kw/old/err" >&2; _kr=$(cat "$_kw/old/rc"); rm -rf "$_kw"; knote reused; return "$_kr"; fi
  mkdir -p "$_kw/new/f"; rm -f "${T:-$_kw}/keep-not"
  # the subshell fails where the command would have: -e as the caller has it, never ignored by keep's own test of the exit
  case $- in *e*) _kse=1 ;; *) _kse='' ;; esac; set +e
  ( [ -z "$_kse" ] || set -e; "$@" ) > "$_kw/new/out" 2> "$_kw/new/err"; _kr=$?; [ -z "$_kse" ] || set -e
  if [ "$_kr" = 0 ] && [ ! -s "$_kw/new/err" ] && [ ! -e "${T:-$_kw}/keep-not" ] && ! grep -q '^unread[[:space:]]' "$_kw/new/out"; then
    for _kx in $_kf; do [ ! -e "$T/$_kx" ] || ( cd "$T" && cp -R "$_kx" "$_kw/new/f/" ); done; echo "$_kr" > "$_kw/new/rc"; date +%s > "$_kw/new/at"
    if [ -n "$_ko" ] && ! { cmp -s "$_kw/old/out" "$_kw/new/out" && cmp -s "$_kw/old/err" "$_kw/new/err" && cmp -s "$_kw/old/rc" "$_kw/new/rc" && diff -r "$_kw/old/f" "$_kw/new/f" > /dev/null 2>&1; }; then
      knote differed; printf '%s\t%s\t%s\n' "$(stamp)" "$_kp" "$_ks" >> "$VIDK_DIR/differed" 2>/dev/null || :; fi
    : > "$_kw/new/done"; mkdir -p "$_ky" && { mv "$_ky/$_kk" "$_kw/gone" 2>/dev/null || :; cp -R "$_kw/new" "$_kw/keep" && mv "$_kw/keep" "$_ky/$_kk" 2>/dev/null || :
      for _kx in "$_ky"/*; do [ "$_kx" = "$_ky/$_kk" ] || mv "$_kx" "$_kw/" 2>/dev/null || :; done; }; fi
  cat "$_kw/new/out"; cat "$_kw/new/err" >&2; rm -rf "$_kw"; knote worked; return "$_kr"; }
# kcall start|full|end (R5, R6): the call's note, <the kept folder>/call, in GitHub manual alone: start, a new note (`start <seconds>`),
# replacing one a call that died left, once the lock is held; full, its `full` line, every part of the call then worked out again
# (refused with no note); end, the call's last line, `call: took <m> min <s> s; <r> of <n> parts reused[; <d> kept results differed:
# <part> <subject>, …]`, its counts the note's, and the note set aside as call.last, so no later read adds to it
kcall() { manual || return 0; _kc=$(kdir) || return 0
  case $1 in
    start) rm -rf "$_kc/lines"; printf 'start %s\n' "$(date +%s)" | put "$_kc/call" ;;   # the lines are the running call's alone (next.sh lines_)
    full) [ -f "$_kc/call" ] || return 1; grep -qx full "$_kc/call" || echo full >> "$_kc/call" ;;
    end) [ -f "$_kc/call" ] || return 0
      awk -F'\t' -v now="$(date +%s)" '$1 ~ /^start / { s = substr($1, 7) + 0 } $1 == "reused" { r++ } $1 == "reused" || $1 == "worked" { n++ }
        $1 == "differed" { d++; D = D (D == "" ? "" : ", ") $2 " " $3 }
        END { t = now - s; if (t < 0) t = 0; printf "call: took %d min %d s; %d of %d parts reused", int(t / 60), t % 60, r, n; if (d) printf "; %d kept results differed: %s", d, D; print "" }' "$_kc/call"
      mvr "$_kc/call" "$_kc/call.last" 2>/dev/null || rm -f "$_kc/call"; rm -rf "$_kc/lines" ;;
  esac; }
