#!/bin/sh
# Purpose: the ticket side's shared helpers (0.26.10.28.4, 9.3 R3, R4, M3, M4), each once: put, the settings reader, the plan-block reader, the
# row-range expander, date to seconds, the timestamp, the answers not given by the owner (0.26.10.29.5, DP-1 R4), the event writer, the lock, the scratch copy's list (FP-P2 F-052) and the stopped landing's recovery (FP-P2 OW-5) and the slow commands' times (BL-B1 R7, took). Each of the 13 ticket scripts, and decisions.sh, loads it from
# beside itself, `. "$HERE/lib.sh"`, after setting HERE; loaded, it defines these, sets one trap (mustread's, below) and runs nothing else. plan.sh
# and develop's own scripts keep their own. Call-cost part 5: the spec model (model, below), which stages.sh loads it for too; run as a
# script, `sh checks/lib.sh model <part> [<file or commit>]`, it gives one part, for a script that does not load it. Call-cost part 4: the
# call's folder (vcf, vcall, below), which github.sh and connect.sh read.
# serves: tickets
# mvr <from> <to> (0.26.11.1.4, R6): the rename tried up to 5 times, 1 s apart, since a synced folder may refuse one for a moment; if every try fails,
# non-zero, with the source and the target as they were. No copy fallback: a record copied over would be seen half written
mvr() { _mn=1; until mv -f "$1" "$2"; do [ "$_mn" -lt 5 ] || return 1; _mn=$((_mn + 1)); sleep 1; done; }
# vgt <a> <b>: version <a> is higher than <b>, compared part by part as numbers
vgt() { awk -v a="$1" -v b="$2" 'BEGIN { n = split(a, x, "."); m = split(b, y, "."); for (i = 1; i <= n || i <= m; i++) if (x[i] + 0 != y[i] + 0) exit !(x[i] + 0 > y[i] + 0); exit 1 }'; }
# put <file>: stdin into a dot file beside it, then renamed in through mvr, so a record is replaced whole and never emptied first (0.26.10.28.1, F3)
put() { _p=$(dirname "$1")/.put.$$.$(basename "$1"); cat > "$_p" && mvr "$_p" "$1"; }
# vid_scratch <dest> [<one more name pattern>] (FP-P2 F-052): .vid/ copied into <dest>/.vid for a dry run's or a re-plan check's scratch repository,
# by the one list of what such a copy leaves out: code, spec.git, results, tmp (the helpers' scratch files), shares (every share bundle, which no dry run reads), landing (a
# stopped landing's mark), replaced (the records a restore kept aside) and the live locks (*.lock, *.lock.steal). The pattern given leaves
# out its names too (replan.sh's second copy, .proposal.*). Run at the project's top level
vid_scratch() { mkdir -p "$1/.vid" || return 1; for _se in .vid/* .vid/.[!.]*; do [ -e "$_se" ] || continue
  case ${_se#.vid/} in code|spec.git|results|tmp|shares|landing|replaced|*.lock|*.lock.steal) continue ;; esac
  if [ -n "${2:-}" ]; then case ${_se#.vid/} in $2) continue ;; esac; fi; cp -R "$_se" "$1/.vid/" || return 1; done; }
# landing_recover (FP-P2 OW-5): one file test, .vid/landing/ in the folder it runs in; only when it exists, land.sh recover beside this file,
# which rolls back a landing stopped from outside (or leaves a running one); a failed recovery ends the entry with its line. Called at the
# top of the named entries alone (connect.sh start, round.sh, queue.sh answer, github.sh tw-hand, next-move.sh call, land.sh <n> and
# draft), never on this file's loading, so never part way through a command, inside a git hook or under the watcher
landing_recover() { [ -d .vid/landing ] || return 0; sh "$HERE/land.sh" recover || exit 1; }
# flagsadded <before> <after> (SC-10b): the lines of planner.sh check in <after> that <before> did not have, the one comparison plan.sh
# change, land.sh's dry run and planner.sh reratify refuse on: a flag is its whole line, counted, added when <after> has a line more
# often than <before>. Two forms read looser, so a change that only moves a row or shrinks a step is not refused for it: a size flag is
# its step's whatever its count, added only when the step holds more rows than it did; a needs flag's `in step <S>` names no step
flagsadded() {
  awk 'function key(l,  i) { if (l ~ /^size /) { i = index(l, " — "); return i ? substr(l, 1, i - 1) : l } if (l ~ /^needs /) gsub(/in step [^ ,]+/, "in step -", l); return l }
    function rows(l,  x) { if (l !~ /^size /) return -1; x = substr(l, index(l, " — ") + 1); sub(/^[^0-9]*/, "", x); return x + 0 }
    FILENAME == ARGV[1] { k = key($0); B[k]++; if (rows($0) > N[k] + 0) N[k] = rows($0); next }
    { k = key($0); C[k]++; if (C[k] > B[k] + 0 || ((k in N) && rows($0) > N[k] + 0)) print }' "$1" "$2"; }
# ruleschg (BL2-3 §7, SP-F70): with the team's rules on record (.vid/tw/post-rules), what the call's read found of them since
# (.vid/round/rules): the sources changed on main and the checks failed on ViD's own open publish, one line; nothing when none did.
# Read by next.sh's warning and by what replan.sh says an apply lacks
ruleschg() { [ -f .vid/tw/post-rules ] && [ -s .vid/round/rules ] || return 0; awk -F'\t' '$1 == "rules-differ" { for (i = 2; i <= NF; i++) o = o (o == "" ? "" : ", ") $i }
    $1 == "rules-check-failed" { c = ""; for (i = 3; i <= NF; i++) c = c (c == "" ? "" : ", ") $i; o = o (o == "" ? "" : "; ") "checks failed on " $2 ": " c }
    END { if (o != "") print o }' .vid/round/rules; }
# EXPORTP (BL-B1 R5.1): the paths github.sh spec-export copies into the export (R2's), the one list: spec-export reads it, and the re-plan's
# fingerprint (replan.sh content) reads the same, never a second copy
EXPORTP='PRD.md DECISIONS.md BASELINE.md ARCHITECTURE.md design/ GRADING-CHECKLIST.md INVENTORY.md STAGES.md'
# skey <key>: .vid/tw/settings' value of `<key>:`, its trailing space trimmed; twkey, the same
skey() { sed -n "s/^$1:[[:space:]]*//p" .vid/tw/settings 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//'; }
twkey() { skey "$1"; }
# slowlim (docs/specs/SLOW-TESTS-SPEC.md, R4): when a test file is slow, the settings' `slow-files:` line, `5 3 2 10` with none: minutes a time; minutes a time, and the hours in all that go with
# them; the minutes from which a file's test analysis goes to the owner. A line that is not four numbers is said, on standard error, and those four are used
slowlim() { _sl=$(skey slow-files); [ -n "$_sl" ] || { echo '5 3 2 10'; return 0; }; printf '%s\n' "$_sl" | awk 'NF == 4 { for (i = 1; i <= 4; i++) if ($i !~ /^[0-9]+([.][0-9]+)?$/) exit; print $1, $2, $3, $4; f = 1 } END { exit !f }' || { echo "the settings' line slow-files: $_sl is not four numbers; 5 3 2 10 are used" >&2; echo '5 3 2 10'; }; }
# homesave (SPEC-ON-GITHUB R5), before a post that tells the dev side of a commit: the spec saved in its home, and the records that name it
# (github.sh home-save: its lines, the reason last; exit 1 when the save is refused, and the caller posts nothing). No process with no home named
homesave() { grep -q '^spec-home:' .vid/tw/settings 2>/dev/null || return 0; sh "$HERE/github.sh" home-save; }
# CONTRACT: the number of the contract with the dev side this ViD writes (contract/CONTRACT.md, line 1). lword <kind>: the description of the
# label on that kind of ViD's work, which says it, read by DevAgent. contractat <auto|manual>: 0 when the newest `contract <n> <mode> at=`
# line of .vid/tw/log says this number, else 1; CTAT that line's number, empty with none. The shell reads it, so a call with nothing new starts no program
CONTRACT=2
# SPECCONTRACT: the number of the contract between the spec side and the planner (contract/spec/CONTRACT.md, line 1)
SPECCONTRACT=3
# askof <issue>, standsfor <issue> (THREE-LAYERS-3): the request of .vid/tw/asks/log whose text went out as that issue of the spec's home; and the change that stands for it by the
# planner's records, the lowest number: open, and the version it has neither sent back nor refused. 1, or nothing, when there is none
# askf <K> <field>: a field of the request, its lines as they are
askf() { awk -v F="$2" 'match($0, /^(want|verb|item|for|words|because|touches|stays|record):/) { k = substr($0, 1, RLENGTH - 1); if (k == F) print substr($0, RLENGTH + 1); next } k == F' ".vid/tw/asks/$1/request" 2>/dev/null; }
askof() { awk -v i="issue=$1" '$1 == "out" { for (n = 4; n <= NF; n++) if ($n == i) k = $2 } END { if (k == "") exit 1; print k }' .vid/tw/asks/log 2>/dev/null; }
standsfor() { [ -s .vid/tw/changes/log ] || return 0; for _sf in $(grep -lE "^answers: #$1 [0-9]+\$" .vid/tw/changes/*/body 2>/dev/null); do awk -v i="#$1" '/^[ \t]*$/ { exit } $1 == "answers:" { f = ($2 == i) } END { exit !f }' "$_sf" || continue; _sf=${_sf%/body}; echo "${_sf##*/}"; done |
  awk 'NR == FNR { if ($1 ~ /^[0-9]+$/ && NF == 1) W["#" $1] = 1; next } $2 in W { S[$2] = $1 } END { for (n in S) if (S[n] ~ /^(seen|checked|review|asked|yes|landed)$/) { x = substr(n, 2) + 0; if (m == "" || x < m) m = x } if (m != "") print m }' - .vid/tw/changes/log; }
# stclosed (contract/spec, S-2's `stages-closed:`): each stage closed (a stage-closed line of .vid/tw/handed, once is enough) or deployed as land.sh
# counts it (a candidate whose D1 passed, not withdrawn but for its tooling, or a production line covering it), one number a line, lowest first
stclosed() { { sed -n 's/^stage-closed \([0-9][0-9]*\) .*/\1/p' .vid/tw/handed 2>/dev/null; for _sc in .vid/decide/stage/*/*/d1/passed; do [ -f "$_sc" ] || continue; _sc=${_sc%/d1/passed}; [ ! -f "$_sc/withdrawn" ] || grep -q '^tooling ' "$_sc/withdrawn" || continue; _sc=${_sc%/*}; echo "${_sc##*/}"; done
    _sp=$(sed -n 's/^production \([0-9][0-9]*\) .*/\1/p' .vid/tw/handed 2>/dev/null | sort -n | tail -n 1); [ -z "$_sp" ] || { sed -n '/^```vid-stages/,/^```$/p' STAGES.md 2>/dev/null | sed -n 's/^[[:space:]]*STAGE-0*\([0-9][0-9]*\)[[:space:]]*|.*/\1/p' | grep . || echo 1; } | awk -v p="$_sp" '$1 + 0 <= p + 0'; } | grep -E '^[0-9]+$' | sort -nu; }
lword() { case $1 in ticket) _lw='a ticket' ;; run) _lw='a close run' ;; grade) _lw='a stage grade' ;; deploy) _lw='a deploy okay' ;; board) _lw='its messages to a DevAgent' ;; *) return 1 ;; esac; printf 'ViD: %s (contract %s)\n' "$_lw" "$CONTRACT"; }
contractat() { CTAT=''; [ -f .vid/tw/log ] || return 1; while IFS=' ' read -r _c1 _c2 _c3 _c4; do [ "$_c1" != contract ] || [ "$_c3" != "$1" ] || CTAT=$_c2; done < .vid/tw/log; [ "$CTAT" = "$CONTRACT" ]; }
# ghmode (GitHub manual, GM-1 S1): the GitHub mode, the owner's newest `setup-answered key=github-mode` line of .vid/plan/setup:
# auto, team (FB-1 C1: retired, an old project's answer, which connect.sh start refuses) or manual; none with no answer (a `github-mode:` line written by hand is no answer). manual: in GitHub manual, or in
# a call /vid mode marks as its own switch to or re-take of GitHub manual (VID_CALLER=mode), which reads under manual's rules
# before the mode is recorded; never in /vid mode's switch to GitHub auto (GM-4 F13, VID_CALLER=mode-auto), which reads under
# auto's rules before the mode is recorded. Every script asks these, never the setup or the caller mark itself (GM-4 F10)
ghmode() { _gm=$(sed -n 's/^setup-answered key=github-mode value="\([a-z]*\)".*/\1/p' .vid/plan/setup 2>/dev/null | tail -n 1); case $_gm in auto|team|manual) echo "$_gm" ;; *) echo none ;; esac; }
# FB-3 A1.6: ownask <n>, an ask number of ViD's own, ten digits beginning with 0 (a stage's grade 0900<N><c>, an owner's grade ask 091<k>, in
# GitHub manual): no issue on GitHub has it, by text or by value
ownask() { case ${1:-} in 0[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) return 0 ;; esac; return 1; }
# RECORDS-REPO: recrepo, ViD's own records repository, the settings' state-repo:; nothing while none is set, and outside GitHub manual none is
# set while it names the spec repository. mvup: the move of the records under way (the newest `state-move` line of .vid/tw/log with no
# `state-cleared` after it), `<to> <from>`, else exit 1. mvd <a lock's session>: where the records moved to, when it says so, else exit 1
recrepo() { _sr=$(skey state-repo); manual || [ "$(printf %s "$_sr" | tr 'A-Z' 'a-z')" != "$(skey spec-repo | tr 'A-Z' 'a-z')" ] || _sr=''; printf '%s\n' "$_sr"; }
mvup() { awk '$1 == "state-move" { v = $2 " " $3; sub(/^to=/, "", v); sub(/ from=/, " ", v) } $1 == "state-cleared" { v = "" } END { if (v == "") exit 1; print v }' .vid/tw/log 2>/dev/null; }
mvd() { case $1 in the-records-moved-to-?*) printf '%s\n' "${1#the-records-moved-to-}" ;; *) return 1 ;; esac; }
manual() { case ${VID_CALLER:-} in mode) return 0 ;; mode-auto) return 1 ;; esac; [ "$(ghmode)" = manual ]; }
# pwait (decisions.sh, architecture.sh): 0 while an analysis's proposal is fresh, so a commit of DECISIONS.md, which it reads, would stale it: its target this HEAD, or
# (P9-5, GitHub manual) another commit with nothing it reads changed since, as replan.sh fresh says; one that could not be read waits
pwait() { [ -f .vid/next/proposal/target ] || return 1
  [ "$(head -n 1 .vid/next/proposal/target)" != "$(git rev-parse -q --verify HEAD 2>/dev/null)" ] || return 0
  manual || return 1; [ "$(sh "$HERE/replan.sh" fresh 2>/dev/null || :)" != stale ]; }
# onrec (FB-3 C3): the tickets on ViD's record, one number a line: each .vid/tw/log publishes and does not withdraw, whatever its
# labels on GitHub. A ticket is one of these or an issue labelled <prefix>ticket, in every reader, both modes
onrec() { awk '$1 == "published" && $2 ~ /^[0-9]+$/ { P[$2] = 1 } $1 == "withdrawn" { delete P[$2] } END { for (n in P) print n }' .vid/tw/log 2>/dev/null | sort -n; }
# notask (the DevAgent communication design §4.3): the lines whose first field is no task ticket's number (its published line's kind=task). A
# task is no plan step, so every count of steps' tickets reads through it; taskns, the tasks' numbers
notask() { awk 'BEGIN { while ((getline l < ".vid/tw/log") > 0) { split(l, x, " "); if (x[1] == "published" && x[3] == "kind=task") K[x[2]] = 1 } } !($1 in K)'; }
taskns() { awk '$1 == "published" && $3 == "kind=task" { print $2 }' .vid/tw/log 2> /dev/null | sort -un; }
# laterof [<ticket>] (the testing strategy, part K): the open items of .vid/plan/later each ticket is asked to show, `<ticket> TAB <row> TAB
# <parts>`: a step's own ticket (kind step or skeleton) each item of its step; any other ticket, a fix or a reached one, an item its
# newest writing holds under *Also shown here*, part for part. The one rule of results.sh, decide.sh and round.sh
laterof() { [ -s .vid/plan/later ] && [ -f .vid/tw/log ] || return 0
  awk -v one="${1:-}" 'FILENAME == ARGV[1] { if (split($0, f, "\t") >= 4 && f[4] == "open") { R[++k] = f[1]; P[k] = f[2]; S[k] = f[3] } next } !k { exit }
    one != "" && $2 != one { next } $1 == "published" { O[++m] = $2; for (i = 3; i <= NF; i++) if (split($i, f, "=") == 2) V[$2, f[1]] = f[2] } $1 == "published" || $1 == "amended" { W[$2] = "issue" } $1 == "noted" { W[$2] = "noted" }
    END { for (j = 1; j <= m; j++) { n = O[j]; own = (V[n, "kind"] ~ /^(step|skeleton)$/); if (!own) { split("", H); on = 0; F = ".vid/tw/out/" W[n] "-" n ".md"
          while ((getline l < F) > 0) { if (l ~ /^(\*|## )/) on = (l == "*Also shown here*"); else if (on && l ~ /^- /) { split(l, f, " "); gsub(/[,:]/, "", f[3]); H[f[2] f[3]] = 1 } } close(F) }
        for (i = 1; i <= k; i++) { ok = own ? (S[i] == V[n, "step"]) : 1; x = P[i]; while (!own && ok && match(x, /(\([0-9]+\)|\[[0-9]+\])/)) { if (!((R[i] substr(x, RSTART, RLENGTH)) in H)) ok = 0; x = substr(x, RSTART + RLENGTH) }
          if (ok) print n "\t" R[i] "\t" P[i] } } }' .vid/plan/later .vid/tw/log; }
# applied (GM-4 F8): the commit the team has, one line, the one reader of it: in GitHub manual the first line of .vid/tw/applied
# (GM M3: every change reaches the team only through the apply), nothing when none is recorded; in every other mode HEAD, where every
# commit of ViD's is exported as it is made, so no record is kept there. A reader that must know there is no recorded version in
# GitHub manual checks manual and an empty applied
applied() { if manual; then sed -n '1s/[[:space:]]*$//p' .vid/tw/applied 2>/dev/null; else git rev-parse -q --verify HEAD 2>/dev/null; fi; }
# appliedat <at>: the commit applied in GitHub manual at that time, from .vid/tw/applied.log (`<commit>\t<at>\t<by>`): the newest set at or
# before it, else the first; nothing with no log
appliedat() { awk -F'\t' -v t="$1" 'NF >= 2 { if (f == "") f = $1; if ($2 <= t) c = $1 } END { print (c != "" ? c : f) }' .vid/tw/applied.log 2>/dev/null; }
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
# waitson [never]: SP-F87, from the plan's steps on stdin (`<step> TAB <builds-on> TAB <fakes>`, each list spaces between), `<step> TAB <a step
# its ticket is blocked by>` a line: each step it builds on, but one that fakes it, or that builds, at any depth, on one that does: the work
# against the fake ends on the real step, so neither may hold its ticket back. never: each pair left so, listed by the plan or not
waitson() { awk -F'\t' -v NV="${1:-}" '{ O[++n] = $1; B[$1] = $2; F[$1] = " " $3 " " }
    function fk(b, s,   m, a, i) { if ((b, s) in V) return V[b, s]; V[b, s] = (index(F[b], " " s " ") > 0); m = split(B[b], a, " "); for (i = 1; i <= m; i++) if (fk(a[i], s)) V[b, s] = 1; return V[b, s] }
    END { for (k = 1; k <= n; k++) { s = O[k]; if (NV != "") { for (j = 1; j <= n; j++) if (O[j] != s && fk(O[j], s)) print s "\t" O[j]; continue }
        c = split(B[s], b, " "); for (j = 1; j <= c; j++) if (!fk(b[j], s)) print s "\t" b[j] } }'; }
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
# record's candidate, staged and setup-hold lines without their labels (FB-8 E1), the six files of planner.sh's hash and RUN-STATE's stage:,
# held-after: and beside: lines, all the stage admission reads
stkey() { { plan_block; grep -E '^(candidate|staged|setup-hold)[[:space:]]' .vid/tw/handed 2>/dev/null | sed 's/[[:space:]]*|[[:space:]]*stand-in.*$//'; for f in PRD.md INVENTORY.md STAGES.md GRADING-CHECKLIST.md ARCHITECTURE.md PLAN.md; do printf '== %s\n' "$f"; cat "$f" 2>/dev/null; done
  grep -E '^(stage|held-after|beside):' .vid/RUN-STATE.md 2>/dev/null; } | cksum | tr -d ' '; }
# RNG: the awk function rng(<id or range>), its ids space-separated: <P>-<a>..<P>-<b> written out at a's width, as the plan reads it; prepended to an awk program
RNG='function rng(y,   a, b, p, lo, hi, w, k, r) { if (y !~ /\.\./) return y; a = y; sub(/\.\..*/, "", a); b = y; sub(/.*\.\./, "", b); p = a; sub(/-[0-9]+$/, "", p)
  lo = a; sub(/^.*-/, "", lo); hi = b; sub(/^.*-/, "", hi); w = length(lo); r = ""; for (k = lo + 0; k <= hi + 0; k++) r = r (r == "" ? "" : " ") sprintf("%s-%0" w "d", p, k); return r }'
# PROF (0.26.11.1.2, R7): the word check, awk functions prepended to a program, the one list: profw(<word>), a word of the list; prof(<line>),
# its first such word, lower case, or ""; profx(<line>), the line with each such word (a run of letters, digits and _) written "(a word)", every other
# character as it was. The writer refuses or blanks by it; the spec export (github.sh exptree) blanks by it and refuses nothing
# TDL-12: MPF, a path of the machine ViD runs on: a word that holds the home folder or the project's own, or names one of macOS's own places (an outside disk, a temporary folder), with the words after it that go on the path
# (a folder's name may hold a space); til, and `~/<folder>/…` too, for the free words of a comment (in a ticket it may be the product's own). mpath gives the
# first, unpath writes each as "(a path on our machine)". A path of any other shape may be a product's address, and stays
MPF='function mpath(l, til,   H, k, i, t, r) { H[1] = ENVIRON["HOME"]; H[2] = ENVIRON["PWD"]; for (k = 1; k <= 2; k++) { sub(/\/+$/, "", H[k]); if (H[k] !~ /^\/./) continue; r = l; t = 0
      while ((i = index(r, H[k])) > 0) { t += i; r = substr(r, i + length(H[k])); if (r ~ /^[A-Za-z0-9_-]/) { t += length(H[k]) - 1; continue } return substr(l, t, length(H[k])) mprest(r) } }
    if (match(l, /(^|[^A-Za-z0-9_.\/-])\/(Volumes|private\/(tmp|var)|var\/folders)\/[A-Za-z0-9]/)) { i = RSTART; if (substr(l, i, 1) != "/") i++; return mprest(substr(l, i)) }
    if (til && match(l, /(^|[^A-Za-z0-9_.\/~-])~\/[A-Za-z0-9]/)) { i = RSTART + RLENGTH - 3; return "~" mprest(substr(l, i + 1)) } return "" }
  function mprest(r) { if (!match(r, /^\/[^ \t"`(),;<>|\047]*( [^ \t"`(),;<>|\047\/]+\/[^ \t"`(),;<>|\047]*)*/)) return ""; r = substr(r, 1, RLENGTH); sub(/[.:!?]+$/, "", r); return r }
  function unpath(l, til,   p, i) { while ((p = mpath(l, til)) != "") { i = index(l, p); l = substr(l, 1, i - 1) "(a path on our machine)" substr(l, i + length(p)) } return l }'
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
# OWNF (DEC-2): the awk function ownf(<a post's first line>), 1 when it is one ViD writes, by the contract's messages (contract/CONTRACT.md, `writer` vid, in an
# issue or a comment), the one source: ViD posts with the owner's sign-in, so who posted it does not tell. After `RM: ` stands what it answers: a question,
# a note, or a fixed word. The dev side's `vid: ` lines are the protocol's too. The look-collect case holds it to every example of the contract. Needs isq
OWNF='function ownf(x) { if (x ~ /^vid: /) return x ~ /^vid: ((amended|replaced|note|withdrawn|reopened|closed|accepted|ticket|fact|decision|again|refused|failed|quiet|move|registry|tell|pull request|this pull request|watch|probe|claimed|started|reported|lost|released|stopped|decide|recovered|notes|devagent|retired)([ .,]|$)|[A-Z]+-[0-9])/
    if (x ~ /^RM: /) return isq(substr(x, 5)) || x ~ /^RM: ([A-Z][A-Z]: |this question waits on the owner|this DevAgent is retired|(known|ruled|answered|landed|closed) )/
    return x ~ /^(Ticket #[0-9]+, part [0-9]+ of [0-9]+, (writing|is replaced)|ViD (is writing this ticket|posts here what it has to say to)|request [A-Z]+-[0-9][^ ]* — |close: [A-Za-z0-9-]+$|grade: (stage|ask)-[0-9]+$|okay: (staging|rehearsal|production|down (staging|production))$|Production(\047s deploy of [0-9a-f]+ has not reported| failed at )|Read [a-z0-9]+-[0-9]+: |Read: production runs this okay|No report that can be read has come since ViD asked again|The newest recovery comment here names no commit ViD knows)/ }'
# WORDF (PD-5): the words of a comment's first line. A list of GitHub's gives a line in its table form (@tsv): a carriage return, a tab and a
# backslash as two characters each. typed(<a line of a list>): the words typed, the line end off, a tab a space. wkey(<words>): what two lines
# are compared by, the same for the words and for any table form of them, which an older ViD kept in its records and posted in its answers.
# Prepended to an awk program; devagent/dev-manager/dm.sh, which ships alone, holds the same line
WORDF='function typed(x) { gsub(/\\\\/, "\002", x); sub(/(\\r|\r)+$/, "", x); gsub(/\\t|\t/, " ", x); gsub(/\002/, "\\", x); return x } function wkey(x,   y) { while ((y = typed(x)) != x) x = y; return x }'
# HOLDF: the awk function hold(<an issue's comments' first lines, \001-joined>, <its labels>, <the labels' prefix>, <the registry's tokens, an array's keys>),
# prepended to an awk program: the DevAgent that holds the issue, a token of the registry, "" none: its earliest mark after the newest `vid: released`,
# else its holder label, which a label pass may not have moved yet. github.sh's tkholder, tell.sh's post and read
HOLDF='function hold(c, l, px, NM,   a, i, m, t) { m = split(c, a, "\001"); t = ""
    for (i = 1; i <= m; i++) { if (a[i] ~ /^vid: released([ \r\\]|$)/) t = ""; else if (t == "" && a[i] ~ /^vid: (claimed|started) [^ ]/) { t = a[i]; sub(/^vid: (claimed|started) +/, "", t); sub(/[ \r\\].*$/, "", t) } }
    if (t in NM) return t; m = split(l, a, ","); for (i = 1; i <= m; i++) if (index(a[i], px "dev-") == 1 && (substr(a[i], length(px) + 5) in NM)) return substr(a[i], length(px) + 5); return "" }'
# QTKF: the awk function qtk(<the read>, <.vid/decide/queue/questions>, <its answers>), prepended to an awk program: a ticket and its pull requests are
# one place where a question stands. qof(<n>) is the ticket of a pull request the read holds, open or merged, else n; OQ[qof(<n>)] is set while any
# question there is unanswered. The one judgement of whether the blocked label may go (queue.sh unblk, tell.sh read)
QTKF='function qof(n) { return (n in TKT) ? TKT[n] : n }
  function qtk(r, q, a,   l, x, D) { while ((getline l < r) > 0) if (l ~ /^(open|merged)\t/) { split(l, x, "\t"); if (x[3] ~ /^[0-9]+$/) TKT[x[2]] = x[3] } close(r)
    while ((getline l < a) > 0) { split(l, x, "\t"); D[x[2]] = 1 } close(a); while ((getline l < q) > 0) { split(l, x, "\t"); if (x[4] != "answered" && !(("question:" x[1]) in D)) OQ[qof(x[2])] = 1 } close(q) }'
# CRITF (the testing strategy, part O): awk functions on a disputed criterion. crit(<a comment's first line>): it raises one; crow(<that line>): the row
# it names. dspw(<a grade's line>): what it names as its proof when its reason begins `disputed:` (after `unclear`, or after `scope:`), its second
# reader's words too, else ""
CRITF='function crit(x) { return index(x, "Question: criterion — ") == 1 } function crow(x) { sub(/^Question: criterion — /, "", x); sub(/[ \t].*$/, "", x); return x }
  function dspw(l) { if (!match(l, /(^[^ ]+ |— also: )(unclear — |(unclear|breached (product|test)) — scope: )disputed: [^ ]/)) return ""; l = substr(l, RSTART + RLENGTH - 1); sub(/ — also: .*$/, "", l); return l }'
# disputes: each disputed criterion on record, `<n> TAB <row> TAB <state> TAB <n>:<k>`: read, for ViD to read first; asked, the owner's; loosen, its new
# words not landed yet (GitHub auto; its ticket's amendment is landf's, below) or not applied (GitHub manual); stands; sent, sent back. One whose new words are there has no line. A row
# that gives way in the disputed one's place has a loosen line of its own; its file gone, it stands all the same, and standard error names the file. Every court that reads a dispute's state reads it here. dgone <n>:<k>: 0 its
# draft's words are in the ticket, 1 not yet, 2 the owner declined it and no other is open
dgone() { _dw=1; for _df in $(grep -lxF "question:$1" .vid/decide/drafts/*/for 2>/dev/null); do _df=${_df%/for}
    if [ -f "$_df/landed" ]; then if manual; then git merge-base --is-ancestor "$(cat "$_df/landed")" "$(applied)" 2>/dev/null || return 1; fi; return 0; fi
    if [ -f "$_df/declined" ]; then _dw=2; elif [ ! -f "$_df/replaced" ]; then return 1; fi; done; return $_dw; }
disputes() { _dq=.vid/decide/queue; grep -q "Question: criterion — " "$_dq/questions" 2>/dev/null || return 0
  awk -F'\t' -v OFS='\t' -v A="$_dq/answers" "$CRITF"'BEGIN { S["loosen"] = "loosen"; S["stands"] = "stands"; S["sent-back"] = "sent"; while ((getline l < A) > 0) { split(l, x, "\t"); V[x[2]] = x[3] } }
    crit($3) { k = "question:" $1; s = (k in V) ? S[V[k]] : ($4 == "asked") ? "asked" : ($4 == "answered") ? "" : "read"; if (s != "") print $2, crow($3), s, $1 }' "$_dq/questions" | while IFS="$(printf '\t')" read -r _dn _dr _ds _dk; do _dc=1
      case $_ds in loosen) dgone "$_dk" && continue || _dc=$?; [ "$_dc" != 2 ] || _ds=stands ;;
        stands) _df=$_dq/dispute/${_dk%%:*}-${_dk#*:}; _do=$(sed -n 's/^other-id: //p' "$_df" 2>/dev/null) || echo "ViD: $_df could not be read: the criterion of $_dr stands, and whether another gives way in its place is not known; decided without it" >&2; [ -z "$_do" ] || { _dc=0; dgone "$_dk" || _dc=$?; [ "$_dc" != 1 ] || printf '%s\t%s\tloosen\t%s\n' "$_dn" "$_do" "$_dk"; } ;; esac
      printf '%s\t%s\t%s\t%s\n' "$_dn" "$_dr" "$_ds" "$_dk"; done; }
# LANDF (R4): an awk function: landf(n, F, S), each id landed after ticket n was published, by the order of the log F: S[id] `gone`, it leaves the
# ticket, as a changed promise is a new one and no evidence for the old counts for it; but a disputed criterion the owner loosened, or the one that gave
# way (the landing's stays=, land.sh, in GitHub auto), stays in the ticket that holds it: `wait` till an amendment restates it there, then
# that amendment's time, from which its evidence counts. Any other landing of it takes it out, for good
LANDF='function landf(n, F, S,   l, x, m, i, k, a, b, r, q, R, V) { split("", S); q = 0; R = ","; while ((getline l < F) > 0) { if (l !~ /^(published|amended|landed) /) continue; m = split(l, x, " ")
    if (x[1] != "landed" && x[2] != n) continue; split("", V); for (i = 3; i <= m; i++) { k = index(x[i], "="); if (k && !(substr(x[i], 1, k - 1) in V)) V[substr(x[i], 1, k - 1)] = "," substr(x[i], k + 1) "," }
    if (x[1] == "landed") { if (!q) continue; k = split(V["ids"], a, ","); for (i = 1; i <= k; i++) if (a[i] != "" && S[a[i]] != "gone") { b = a[i]; sub(/-T[0-9]+$/, "", b); S[a[i]] = (index(V["stays"], "," b ",") && index(R, "," b ",")) ? "wait" : "gone" }; continue }
    q = 1; R = V["rows"]; for (r in S) { b = r; sub(/-T[0-9]+$/, "", b); if (S[r] == "gone") continue; if (!index(R, "," b ",")) S[r] = "gone"; else if (index(V["restated"], "," b ",")) S[r] = substr(V["at"], 2, length(V["at"]) - 2) } } close(F) }'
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
# epochs (R12-SPEED part A): stdin's tab-separated lines, each with the epoch of its last field after it, as epoch gives it, all in one
# awk; a time of another form, or of no such day, goes to epoch itself
epochs() { awk -F'\t' 'function dy(y, m, d,   a) { a = int((14 - m) / 12); y = y + 4800 - a; m = m + 12 * a - 3; return d + int((153 * m + 2) / 5) + 365 * y + int(y / 4) - int(y / 100) + int(y / 400) - 2472633 }
    function dim(y, m) { return m == 2 ? ((y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)) ? 29 : 28) : ((m == 4 || m == 6 || m == 9 || m == 11) ? 30 : 31) }
    { x = $NF; e = "?"; if (x ~ /^[12][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]T[0-2][0-9]:[0-5][0-9]:[0-5][0-9]Z$/) { y = substr(x, 1, 4) + 0; m = substr(x, 6, 2) + 0; d = substr(x, 9, 2) + 0; h = substr(x, 12, 2) + 0
        if (y >= 1970 && m >= 1 && m <= 12 && d >= 1 && d <= dim(y, m) && h <= 23) e = sprintf("%.0f", dy(y, m, d) * 86400 + h * 3600 + substr(x, 15, 2) * 60 + substr(x, 18, 2)) }
      print $0 "\t" e }' | while IFS= read -r _el; do case $_el in *"	?") _el=${_el%"	?"}; printf '%s\t%s\n' "$_el" "$(epoch "${_el##*	}")" ;; *) printf '%s\n' "$_el" ;; esac; done; }
# hstages <file of ticket numbers> (R12-SPEED part A; GM-3 S2): `HS TAB <n> TAB <stage>` for each whose recorded writing's header names
# kind step or skeleton and a stage, in the file's order, in one pass; next.sh's triggers and plan.sh's warnings read it. A writing that
# is there and cannot be read is named, and it ends 2 (P9-3)
hstages() { cut -f1 "$1" | while IFS= read -r _hn; do [ ! -f ".vid/tw/out/issue-$_hn.md" ] || printf '%s\n' "$_hn"; done | awk '{ n = $1; F = ".vid/tw/out/issue-" n ".md"; h = 0; k = ""; v = ""
    while ((r = (getline l < F)) > 0) { if (l ~ /^## /) { h = (l ~ /^## Header[ \t]*$/); continue } if (!h) continue
      if (index(l, "- kind: ") == 1) k = substr(l, 9); else if (index(l, "- stage: ") == 1) { v = substr(l, 10); sub(/,.*/, "", v); gsub(/[ \t]/, "", v) } } close(F)
    if (r < 0) { print "ViD: refused — " F " cannot be read" > "/dev/stderr"; exit 2 }
    if (k ~ /^(step|skeleton)[ \t]*$/ && v ~ /^[0-9]+$/) print "HS\t" n "\t" v }'; }
# stamp, now: the UTC time, ISO
stamp() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
now() { stamp; }
# prog on|now|stop|parts|done [<words>…] (FB-3 D2): the progress of a long call, beside the chat (checks/face.sh wait …); it prints
# nothing and never fails the call
prog() { [ "$1" != on ] || PRG_=${2:-}; sh "$HERE/face.sh" wait "$@" > /dev/null 2>&1 || :; }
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
# Automated mode: the owner's own words, `answers: auto <UTC>` in RUN-STATE (queue.sh control auto), let ViD answer in their place, --by delegate, in
# GitHub auto alone. autono: why such an answer is refused now, in one line, or nothing while the mode is on
autono() { if manual; then echo "in GitHub manual every question is the owner's: automated mode is GitHub auto's alone"
  else grep -q '^answers:[[:space:]]*auto ' .vid/RUN-STATE.md 2>/dev/null || echo "automated mode is off, so every question is the owner's: they switch it on in their own words, sh checks/queue.sh control auto on \"<their words>\""; fi; }
# autodr <a draft's folder>: what in it is the owner's to say yes to while the mode is on, or nothing: whatever adds to or changes the spec, a decision, a
# test or the plan. What passes: a new row, and its place in the plan, that the owner's answer or a broken promise asked for
autodr() { _ax=$1; for _af in deleted design map; do [ ! -e "$_ax/$_af" ] || { echo "it $([ "$_af" = deleted ] && echo 'deletes a file' || echo 'changes the design')"; return 0; }; done
  _ad() { git show "$(cat "$_ax/base"):$1" 2>/dev/null | diff - "$_ax/files/$1" | grep '^[<>]'; }
  for _af in $(cd "$_ax/files" 2>/dev/null && find . -type f | sed 's/^\.\///'); do case $_af in INVENTORY.md|PLAN.md) ;; *) ! _ad "$_af" | grep -q . || { echo "it changes $_af, and what adds to or changes the spec waits for them"; return 0; } ;; esac; done
  [ -f "$_ax/files/INVENTORY.md" ] || return 0; ! _ad INVENTORY.md | grep -q '^< *[^ ]' || { echo 'it changes or takes out a row, a weaker or another promise'; return 0; }
  _ad INVENTORY.md | grep -q '^> *[^ ]' || return 0; [ -s "$_ax/for" ] || { echo 'it adds a row and names no answer that asked for it, a new promise'; return 0; }
  awk -F'\t' -v A=.vid/decide/queue/answers 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); V[x[2]] = x[3]; B[x[2]] = x[5] } } !NF || /^later:/ { next } !($0 in V) || V[$0] !~ (B[$0] == "owner" ? "^(-|row|fix|e|test|act.*)$" : "^(row|fix)$") { print "it adds a row for " $0 ", which no broken promise asked for, a new promise"; exit }' "$_ax/for"; }
# lread <file> planner|stages <args…> (0.26.11.1.2, R6): `sh "$HERE/<planner|stages>.sh" <args…>`, the plan's rows or the stage scope,
# into <file> whole. A failed read is never an empty list: it prints `ViD <script>: refused — the plan's rows cannot be read (checks/planner.sh
# rows): <its first error line>` (the stage scope's alike) and returns 1. mustread: the same, then the script stops, exit 1, from inside a $(…)
# or a pipe too: its USR1 reaches the script's own shell, whose trap exits 1 (a subshell's exit alone would leave the script going on)
lread() { _lf=$1; _lx=$2; shift 2; if sh "$HERE/$_lx.sh" "$@" > "$_lf" 2> "$_lf.err"; then rm -f "$_lf.err"; return 0; fi
  case $_lx in planner) _lw="the plan's rows" ;; *) _lw='the stage scope' ;; esac; _le=$(grep -v '^[[:space:]]*$' "$_lf.err" 2>/dev/null | head -n 1)
  _la=$(printf ' %s' "$@"); echo "ViD $(basename "$0" .sh): refused — $_lw cannot be read (checks/$_lx.sh$_la): ${_le:-it failed with no message}" >&2; rm -f "$_lf" "$_lf.err"; return 1; }
mustread() { lread "$@" || { kill -s USR1 $$ 2>/dev/null; exit 1; }; }
trap 'exit 1' USR1
# sigend: INT and TERM end the script, exit 1, so its EXIT trap runs, and it says so: the one place such an end is said
sigend() { trap 'STS_=1; echo "ViD $(basename "$0" .sh): stopped — a signal from outside (INT or TERM) ended it" >&2 || :; exit 1' INT TERM; }
# stopsay <exit> <line>: an entry a skill runs (next-move.sh, round.sh; each exit 1 of connect.sh has its line) that ends on exit 1 with nothing said of why says where it
# stopped, one line on standard error; first in its EXIT trap, `stopsay $? "${LINENO:-}"`, its own return the exit it was given. STS_, set by
# what says why itself. The functions and the line are bash's; another shell names the part the call was at (prog on) alone
STS_=''; PRG_=''
stopsay() { [ "$1" = 1 ] && [ -z "$STS_" ] || return "$1"; _sw=''
  [ -z "${BASH_VERSION:-}" ] || eval '_sw=" at line $2"; [ "${FUNCNAME[1]:-main}" = main ] || _sw="$_sw, in ${FUNCNAME[1]}"'
  echo "ViD $(basename "$0" .sh): stopped$_sw${PRG_:+, at \"$PRG_\"} (exit $1), with nothing said of why" >&2 || :; return "$1"; }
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
# agent-turn-limit, deploy; an empty field -, the limits 604800 (seven days), 10800 and 500 when not given. Nothing with no registry
devagents() { { cat .vid/tw/settings 2>/dev/null || :; } | awk -F'|' "$LANEF"'
    function d(v, x) { return v == "" ? (x == "" ? "-" : x) : v }
    /^team:/ { lteam($0); next } /^devagent:/ { D[++nd] = substr($0, 10) }
    END { lend(); for (i = 1; i <= nd; i++) { n = split(D[i], a, "|"); for (j in K) delete K[j]; st = 0
        for (j = 2; j <= n; j++) { f = ltrim(a[j]); if (f == "stage") st = 1; else if (match(f, /^[a-z-]+:/)) K[substr(f, 1, RLENGTH - 1)] = ltrim(substr(f, RLENGTH + 1)) }
        m = split(K["lanes"], b, /[ \t]+/); ls = ""; for (j = 1; j <= m; j++) if (b[j] != "" && b[j] != "-") ls = ls (ls == "" ? "" : " ") lalias(b[j])
        printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n", d(ltrim(a[1])), d(ls), st, d(K["engineer"]), d(K["model"]), d(K["time-limit"], 604800),
          d(K["agent-time-limit"], 10800), d(K["agent-turn-limit"], 500), d(K["deploy"]) } }' |
  while IFS="$(printf '\t')" read -r _dn _dr; do printf '%s\t%s\t%s\n' "$_dn" "$(dtoken "$_dn" || echo -)" "$_dr"; done; }
# devstart [<token>] [<repository>] (CODEX-REPAIRS R3): the whole start line of that DevAgent, or, with none named, of the one that does stage work, by its registered
# model: the typed line, then `, in a new <program> conversation …`. One no longer in the settings is read from its line in the registry's body as last
# written; with no line there, or one with `engineer: -`, made where nothing was known of it, nothing is printed
devstart() { _ds=$(devagents | awk -F'\t' -v t="${1:-}" '(t == "" ? ($4 == 1) : ("t" $2 == "t" t)) { print $6 "\t" $1; exit }')
  [ -n "$_ds" ] || [ -z "${1:-}" ] || _ds=$({ cat .vid/tw/registry-body 2>/dev/null || :; } | awk -v t="$1" '/^devagent: / { n = split(substr($0, 11), a, / [|] /); k = e = ""; m = "-"
    for (i = 2; i <= n; i++) { if (a[i] ~ /^token: /) k = substr(a[i], 8); if (a[i] ~ /^engineer: /) e = substr(a[i], 11); if (a[i] ~ /^model: /) m = substr(a[i], 8) } if ("t" k == "t" t && e != "" && e != "-") { print m "\t" a[1]; exit } }')
  [ -n "$_ds" ] || return 0; _dl=${2:-$(skey repo)}; _dl="vid:vid-devagent ${_dl:-<owner/repo>} '$(printf %s "${_ds#*"$(printf '\t')"}" | sed "s/'/'\\\\''/g")'"
  case $_ds in gpt-*) echo "\$$_dl, in a new Codex conversation on ${_ds%%"$(printf '\t')"*}, with full access" ;; *) echo "/$_dl, in a new Claude Code conversation" ;; esac; }
# steplane <step> (PD §5): the step's lane in the plan block, as lanealias reads it; a step that names none (or -) is in the setup's one lane
# when it has one, else -; nothing for a step the block does not hold
steplane() { { cat .vid/tw/settings 2>/dev/null || :; printf '\001\n'; plan_block; } | awk -v s="$1" "$LANEF"'
    $0 == "\001" { b = 1; lend(); next } !b { if (/^team:/) lteam($0); next }
    /^step[ \t]/ { id = $0; sub(/^step[ \t]+/, "", id); sub(/[ \t]*\|.*/, "", id); if (id != s) next; n = split($0, a, "|"); ln = ""
      for (i = 2; i <= n; i++) { f = ltrim(a[i]); if (f ~ /^lane:/) ln = ltrim(substr(f, 6)) }
      if (ln == "" || ln == "-") { if (nl == 1) for (x in LN) ln = x; else ln = "-" } else ln = lalias(ln); print ln; exit }'; }
# ---- The call's derived parts (call-cost design §4.3, §4.5; part 6) ----
# BL2-2's keep (keepstart, kbase, keep, ksel, kcall's reuse counts) is cut (§4.5): nothing derived from the records is kept across
# calls; the spec model alone is (model, below), by the content it reads. A part of the call (the call's lines, what the writer owes,
# the re-plan's pending, the team's changes, the rows each ticket quotes that differ, the applied commit's rows table, readiness, the
# publish warnings, the planner's tables, the owner's list) is worked out at most once between two writes of the call and kept in the
# call's folder (vcf: <git dir>/vid-call, part 4's), under parts/: outside .vid/, never saved, never committed, read by no later
# call (the end removes the folder). With no call's folder (no call running, GitHub auto's round until it has a folder of its own, a
# scratch copy) nothing is kept and every part is worked out. VIDD_OFF set: every part worked out, nothing read or kept (the
# equivalence court's fresh side).
# Any write drops every part (§4.3): the parts are kept under the call's state, dstate, the content of everything a part may read, and a
# part asked under another state finds every part dropped (parts/ emptied, then the new state written in it). So a write of any kind,
# a record, a commit, a staged file, a spec file, the read merged after a post, drops them all, whoever writes it. The state: HEAD; the
# index's entries; each tracked file the working tree changes and each untracked file outside .vid/ by its content (a symlink by its
# target as text, never followed; a nested repository or linked worktree by its HEAD); every file under .vid/ by its content (a clone
# there by its refs) but the panel's (.vid/face/), the pages (.vid/pages/), the helpers' scratch files (.vid/tmp/) and the lock folders (*.lock, *.lock.steal), which a part's
# own run and the panel write while a call runs and whose content no part's lines depend on (next-page.sh's plan.cache under .vid/face/
# is keyed by the content it holds). In GitHub auto's round (its folder, vround: part 8) the round's scratch is in no state either: the
# files of .vid/round/ but GitHub's reads and what they keep there (DROUNDIN: every name of .vid/round/ a script other than round.sh
# and the close scripts reads, `grep -on '\.vid/round/[A-Za-z0-9_.-]*' checks/*.sh | grep -v '^checks/round.sh'`; round.sh's own
# and the closes' scratch, read back by the process that wrote it, is not), .vid/decide/tmp.* (a work folder, never saved), and
# .vid/lock-at, .vid/state-at and .vid/console-at (the lock's and the saves' own, read by github.sh alone), each written while nothing a part reads
# changed. Read with GIT_OPTIONAL_LOCKS=0 and through git status, never git diff, so working it out writes no index.
# The time is in no state: a part kept in a call is the call's (a day's count in a line is the one the call first worked out).
# dstart: a read entry (next.sh triggers, pending, changes and differ, replan.sh ready, plan.sh warnings) works the state out once,
#   at the top of the repository, and passes it (VIDD_STATE, VIDD_TOP) to every script beneath it, which writes nothing; any other
#   script asking a part works the state out itself. A write path (replan.sh apply) passes none on
# dpart <part> <subject> <files> <command> [<arg>…]: the command's result, reused or worked out. The result is what it prints (its
#   standard output and standard error), its exit and the files named (in $T) it leaves. Kept only when whole: exit 0, nothing on
#   standard error, no `unread` line, no $T/keep-not file left (a part's own word that what it printed is not whole, as writer.sh
#   due1 leaves it). Its key is the part, the subject, the scripts' code (dcode: every *.sh and lib/*.sh of the script's folder by name and content,
#   so the plugin's scripts and a project's checks/ brought to them share a part, and a copy that differs shares none) and the VID_
#   variables (dvars), never in the state, so a script run under another variable drops nothing. dvars leaves out the panel's (VID_PROG_*), the call's folder's (VID_CALL_DIR), the counter's (VID_COUNT_D),
#   next.sh read's (VID_READ_TICKETS), VID_NEXT_NOREADY (read by next.sh triggers_ alone, `grep -n VID_NEXT_NOREADY checks/*.sh`:
#   the lines part names it in its subject) and VID_CALLER but its values mode and mode-auto (`grep -n 'VID_CALLER:-' checks/*.sh`:
#   every script a part runs compares it with those alone, lib.sh's manual among them; next, round and none read alike); an entry is written whole in a scratch
#   folder and moved into place. Each part worked out, reused or dropped adds a line to the folder's log (`worked|reused <part>
#   <subject>`, `dropped`), which the cases read
dvars() { export -p | while IFS= read -r _dvl; do case $_dvl in
      *' VID_PROG_'*|*' VID_CALL_DIR='*|*' VID_COUNT_D='*|*' VID_CALLER='*|*' VID_NEXT_NOREADY='*|*' VID_READ_TICKETS='*) ;; *' VID_'*) printf '%s\n' "$_dvl" ;; esac; done
  case ${VID_CALLER:-} in mode|mode-auto) echo "caller $VID_CALLER" ;; esac; }   # the shell's own list (export -p, sorted), no program started
dcode() { [ -n "${VIDD_CODE:-}" ] && [ "${VIDD_CODEAT:-}" = "${HERE:-.}" ] && return 0
  VIDD_CODE=$(cd "${HERE:-.}" && { ls *.sh lib/*.sh; cat *.sh lib/*.sh; } 2>/dev/null | git hash-object --stdin) && [ -n "$VIDD_CODE" ] || return 1; VIDD_CODEAT=${HERE:-.}; export VIDD_CODE VIDD_CODEAT; }
DROUNDIN='read read.prev eco hub folder rules rules-at watch watch-unread code-main code-url code-results reports-skipped devagents dev board board-body review wait'
dstate() { _db=$(mktemp -d) || return 1; _dsr=''; case ${VID_CALL_DIR:-} in */vid-round) _dsr=1 ;; esac
  { echo "head $(git rev-parse -q --verify HEAD 2>/dev/null || echo none)"
    GIT_OPTIONAL_LOCKS=0 git status --porcelain -z --no-renames --untracked-files=no > "$_db/s" || return 1
    GIT_OPTIONAL_LOCKS=0 git ls-files -s -z | tr '\000' '\n'; tr '\000' '\n' < "$_db/s" | awk 'substr($0, 2, 1) == "D" { print "gone " substr($0, 4) }'; } > "$_db/b" || { rm -rf "$_db"; return 1; }
  find .vid -path .vid/tmp -prune -o -name objects -prune -o -type f -name HEAD -print 2>/dev/null | while IFS= read -r _dh; do _dh=${_dh%/HEAD}; [ ! -d "$_dh/objects" ] || [ ! -d "$_dh/refs" ] || printf '%s\n' "$_dh"; done > "$_db/g"
  set -- .vid -path .vid/tmp -prune -o; while IFS= read -r _dh; do set -- "$@" -path "$_dh" -prune -o; done < "$_db/g"
  { tr '\000' '\n' < "$_db/s" | awk '{ y = substr($0, 2, 1) } y != " " && y != "D" { print substr($0, 4) }'
    GIT_OPTIONAL_LOCKS=0 git ls-files -o -z -- ':(exclude).vid' | tr '\000' '\n'
    if [ ! -d .vid ]; then :; elif [ -z "$_dsr" ]; then find "$@" -type f -print | LC_ALL=C grep -Ev '^\.vid/(face|pages)/|\.lock(\.steal)?(/|$)'
    else find "$@" -type f -print | LC_ALL=C awk -v K=" $DROUNDIN " '/^\.vid\/(face|pages)\// || /\.lock(\.steal)?(\/|$)/ || /^\.vid\/(lock-at|state-at|console-at)$/ || /^\.vid\/decide\/tmp\./ { next }
        /^\.vid\/round\// { n = substr($0, 12); sub(/\/.*/, "", n); if (!index(K, " " n " ")) next } { print }'; fi; } | LC_ALL=C sort -u > "$_db/w"
  : > "$_db/wf"; : > "$_db/wo"
  while IFS= read -r _dh; do _dx=${_dh%/}
    if [ -L "$_dx" ]; then printf 'link %s %s\n' "$_dx" "$(readlink "$_dx" 2>/dev/null || :)" >> "$_db/wo"
    elif [ -f "$_dx" ]; then printf '%s\n' "$_dh" >> "$_db/wf"
    else _dq=none; [ ! -e "$_dx/.git" ] || _dq=$(git -C "$_dx" rev-parse -q --verify HEAD 2>/dev/null) || _dq=none
      printf 'entry %s %s\n' "$_dx" "$_dq" >> "$_db/wo"; fi; done < "$_db/w"
  if [ -s "$_db/wf" ]; then git hash-object --no-filters --stdin-paths < "$_db/wf" > "$_db/wh" || { rm -rf "$_db"; return 1; }; paste "$_db/wf" "$_db/wh" >> "$_db/b"; fi
  cat "$_db/wo" >> "$_db/b"
  while IFS= read -r _dh; do echo "clone $_dh"; git --git-dir="$_dh" for-each-ref --format='%(objectname) %(refname)' 2>/dev/null; git --git-dir="$_dh" symbolic-ref -q HEAD 2>/dev/null || :; done < "$_db/g" >> "$_db/b"
  git hash-object "$_db/b"; _dr=$?; rm -rf "$_db"; return "$_dr"; }
# dstart: see above; nothing outside a call's folder, at a folder that is no repository's top, or with VIDD_OFF
dstart() { [ -z "${VIDD_OFF:-}" ] && [ -e .git ] && vcf > /dev/null || return 0
  [ -n "${VIDD_STATE:-}" ] && [ "${VIDD_TOP:-}" = "$(pwd -P)" ] && return 0
  if _dss=$(dstate 2>/dev/null); then VIDD_STATE=$_dss; VIDD_TOP=$(pwd -P); export VIDD_STATE VIDD_TOP; fi; }
# dpon: the parts' folder (DPD) under this state, the parts of another state dropped first; 1 when nothing is kept here
dpon() { [ -z "${VIDD_OFF:-}" ] && [ -e .git ] || return 1; _dpc=$(vcf) || return 1
  if [ -n "${VIDD_STATE:-}" ] && [ "${VIDD_TOP:-}" = "$(pwd -P)" ]; then _dps=$VIDD_STATE; else _dps=$(dstate 2>/dev/null) || return 1; fi
  DPD=$_dpc/parts; _dpo=''; [ ! -f "$DPD/state" ] || IFS= read -r _dpo < "$DPD/state" || :
  [ "$_dpo" = "$_dps" ] && return 0
  [ ! -d "$DPD" ] || { mv "$DPD" "$_dpc/parts.gone.$$" 2>/dev/null && rm -rf "$_dpc/parts.gone.$$"; dplog dropped; } || :
  mkdir -p "$DPD" 2>/dev/null && printf '%s\n' "$_dps" > "$DPD/.state.$$" && mv -f "$DPD/.state.$$" "$DPD/state" || return 1; }
dpart() { _dpp=$1; _dpj=$2; _dpf=$3; shift 3
  dpon || { "$@"; return $?; }
  dcode && _dpk=$({ printf '%s\n%s\n%s\n' "$_dpp" "$_dpj" "$VIDD_CODE"; dvars; } | git hash-object --stdin) && _dpe=$DPD/$_dpp/$_dpk || { "$@"; return $?; }
  if [ -f "$_dpe/done" ]; then
    for _dpx in $_dpf; do [ ! -e "${T:?}/$_dpx" ] || rm -rf "${T:?}/$_dpx"; [ ! -e "$_dpe/f/$_dpx" ] || cp -R "$_dpe/f/$_dpx" "$T/$_dpx"; done
    cat "$_dpe/out"; dplog "reused $_dpp $_dpj"; return 0; fi
  # (the steps below start as few programs as they can: each test first, the shell's own where it can)
  _dpw=$(mktemp -d "$DPD/.w.XXXXXX") || { "$@"; return $?; }; [ -z "$_dpf" ] || mkdir "$_dpw/f"; [ ! -e "${T:-$_dpw}/keep-not" ] || rm -f "${T:-$_dpw}/keep-not"
  # the subshell fails where the command would have: -e as the caller has it, never ignored by the test of the exit here
  case $- in *e*) _dpz=1 ;; *) _dpz='' ;; esac; set +e
  ( [ -z "$_dpz" ] || set -e; "$@" ) > "$_dpw/out" 2> "$_dpw/err"; _dpr=$?; [ -z "$_dpz" ] || set -e
  cat "$_dpw/out"; [ ! -s "$_dpw/err" ] || cat "$_dpw/err" >&2
  if [ "$_dpr" = 0 ] && [ ! -s "$_dpw/err" ] && [ ! -e "${T:-$_dpw}/keep-not" ] && ! grep -q '^unread[[:space:]]' "$_dpw/out"; then
    for _dpx in $_dpf; do [ ! -e "$T/$_dpx" ] || ( cd "$T" && cp -R "$_dpx" "$_dpw/f/" ); done; echo "$_dpr" > "$_dpw/rc"; : > "$_dpw/done"
    { [ -d "$DPD/$_dpp" ] || mkdir -p "$DPD/$_dpp"; } 2>/dev/null && { [ ! -e "$_dpe" ] || rm -rf "$_dpe"; } && mv "$_dpw" "$_dpe" 2>/dev/null || :; fi
  [ ! -e "$_dpw" ] || rm -rf "$_dpw"; dplog "worked $_dpp $_dpj"; return "$_dpr"; }
# dplog <line>: a line of the call's plog (_dpc, the call's folder), and, VID_COUNT_D naming a file (the counter's, §10.1), `part <line>`
# there too (part 8: the round's folder is removed at its end, so a count of the round reads its parts there)
dplog() { printf '%s\n' "$1" >> "$_dpc/plog" 2>/dev/null; [ -z "${VID_COUNT_D:-}" ] || printf 'part %s\n' "$1" >> "$VID_COUNT_D" 2>/dev/null || :; }
# ---- The call's folder (call-cost design §4.4, C5, C6; part 4) ----
# <git dir>/vid-call, outside .vid/: never saved, never committed, in no kept result's base. connect.sh start fills it while it connects
# (its own scratch folder, VID_CALL_DIR, before the lock is held) and puts it in place once it holds the lock, replacing one a call
# that died left; connect.sh end sets it aside and removes it. Nothing in it is read by a later call. It holds:
#   session  the call's session, the lock's holder: CLAUDE_CODE_SESSION_ID, else .vid/lock-session
#   auth     gh's sign-in, as `gh auth status` printed it once at the connect (C6); github.sh's auth reads it, and drops it when a call
#            fails and gh auth status then fails too, so a sign-in lost mid-call is refused with gh's words
#   repos    the repositories' addresses and visibility, `<owner/name> TAB <url> TAB <true|false|-> TAB <permission or ->` a line,
#            each read once a call (github.sh rurl, rpriv)
#   heads    the state repository's address, then its heads as the restore read them (git ls-remote --heads): the lock's take
#            right after it reads its lock there, once, and removes them
#   count    one line a GitHub call: each gh call (ghc; a read of several pages, one line, but the hub's open pull requests a line a page, part 8), each git ls-remote and fetch (gn) and each push github.sh makes
#   read, posted, hub   call-cost part 8, GitHub manual: round.sh's mark of a read made in this call; the issues this call's writes named
#            since its last whole read (github.sh gpost), read again by own work's scoped reads; the hub's read once a call (ok or failed)
# vcf: the folder this process uses, printed, or exit 1 with none: VID_CALL_DIR when set and a folder (connect.sh's, before the lock is
# held and after its end set the folder aside; GitHub auto's round's, vround), else <git dir>/vid-call when its session is this
# process's. None for GitHub auto's round (VID_CALLER=round in GitHub auto) but through VID_CALL_DIR, which only round.sh step and next
# set (vround), so its wait uses none: GitHub manual's reads, steps and accepts carry the same mark and are the call's
# vgd: the git dir, <here>/.git when it is a folder (no process), else git's answer; vme: this process's session, CLAUDE_CODE_SESSION_ID,
# else .vid/lock-session's line; vline <file>: its first line (read, no process). Each read at every github.sh start, so none starts a program
vgd() { if [ -d .git ]; then printf '%s\n' "$PWD/.git"; else git rev-parse --absolute-git-dir 2>/dev/null; fi; }
vline() { _vl=''; [ -f "$1" ] && IFS= read -r _vl < "$1"; [ -n "$_vl" ] || return 1; printf '%s\n' "$_vl"; }
vme() { if [ -n "${CLAUDE_CODE_SESSION_ID:-}" ]; then printf '%s\n' "$CLAUDE_CODE_SESSION_ID"; else vline .vid/lock-session; fi; }
vcf() { if [ -n "${VID_CALL_DIR:-}" ]; then [ -d "$VID_CALL_DIR" ] || return 1; printf '%s\n' "$VID_CALL_DIR"; return 0; fi
  case ${VID_CALLER:-} in round) [ "$(ghmode)" != auto ] || return 1 ;; esac
  _vg=$(vgd) && [ -n "$_vg" ] && [ -d "$_vg/vid-call" ] || return 1
  _vm=$(vme) && _vs=$(vline "$_vg/vid-call/session") && [ "$_vs" = "$_vm" ] || return 1
  printf '%s\n' "$_vg/vid-call"; }
# vcall start <folder> | aside: start, the folder given put in place as <git dir>/vid-call, its session this process's (one a call that
# died left replaced); aside, this session's folder renamed <git dir>/vid-call.end.<pid> and that path printed, so a start of another
# session after the lock is freed never finds it, nor loses its own to this end. Each non-zero when it cannot
vcall() { _vg=$(vgd) && [ -n "$_vg" ] || return 1; _vd=$_vg/vid-call; _vm=$(vme) || return 1
  case $1 in
    start) [ -d "${2:-}" ] || return 1; printf '%s\n' "$_vm" > "$2/session" || return 1; rm -rf "$_vd"; mv "$2" "$_vd" ;;   # the folder given moved, not copied
    aside) _vs=$(vline "$_vd/session") && [ "$_vs" = "$_vm" ] || return 1; mv "$_vd" "$_vd.end.$$" || return 1; printf '%s\n' "$_vd.end.$$" ;;
    *) return 1 ;;
  esac; }
# vround start | use | end (call-cost part 8, §4.4): GitHub auto's round's folder, <git dir>/vid-round, the call's folder of one round,
# from round.sh step to the end of round.sh next, exported to every script they run as VID_CALL_DIR (vcf): the sign-in checked once,
# the addresses, the count, the parts (dpart), as a call's. start, at step's start, a new one, any a round that died left replaced
# (set aside, then removed); use, at next's start, the step's when its session is this process's (vme), else a new one; end, at
# next's end, set aside and removed. round.sh wait, and every other process, sets none, so nothing in it is read by a later round.
# VIDD_OFF set (the round's equivalence court's fresh side), none: the round as before part 8, with no folder (1, nothing written)
vround() { [ -z "${VIDD_OFF:-}" ] || return 1; _vg=$(vgd) && [ -n "$_vg" ] && _vm=$(vme) || return 1; _vd=$_vg/vid-round
  case $1 in
    use) _vs=''; [ ! -d "$_vd" ] || _vs=$(vline "$_vd/session") || _vs=''; [ "$_vs" = "$_vm" ] || vround start || return 1 ;;
    start) [ ! -e "$_vd" ] || { mv "$_vd" "$_vd.end.$$" && rm -rf "$_vd.end.$$"; } || return 1; mkdir "$_vd" && printf '%s\n' "$_vm" > "$_vd/session" || return 1 ;;
    end) unset VID_CALL_DIR; [ ! -e "$_vd" ] || { mv "$_vd" "$_vd.end.$$" && rm -rf "$_vd.end.$$"; }; return 0 ;;
    *) return 1 ;;
  esac; VID_CALL_DIR=$_vd; export VID_CALL_DIR; }
# ---- The spec model, kept by the content it reads (call-cost design §4.2, part 5) ----
# model <part> [<file or commit>]: one part of the spec model on standard output, worked out at most once for one key and kept in the
# project's git folder, <git dir>/vid-cache/spec-model/<part>/<key> (the kept folder, the one place a read may write), outside .vid/: never saved (github.sh state-save copies a fixed list of .vid/
# names, and the state's bundle carries refs alone) and never committed; or in VIDM_DIR when a caller named it (mdir: the planner names
# it before it moves into its scratch copy, where git finds no repository). The key is the content of what the part reads, never a
# file's name, so each version a script reads has its own entry (the working tree's PRD.md, HEAD's, the applied commit's, the spec
# folder's copy, a proposal's, a review's snapshot) and one content read under two names has one; the code key, the content of the
# scripts that derive the part, is in the same hash, so a change to one of them works its parts out again. A part is kept only when
# whole (exit 0, nothing on standard error); a kept part is printed alone, exit 0. A part's newest 64 entries are kept, the older
# removed when one is added. VIDM_OFF set: every part worked out, nothing read or kept (the equivalence court's fresh side).
# VID_COUNT_D naming a file: each part worked out adds `model <part> <its key's first 12>` to it, a kept one nothing (§10.1).
# What each part reads, its key, with the search that shows its script reads nothing else:
#   prd [<file>|<commit>]   prd.sh --effective of the file (PRD.md when none is named), or, when no such file is there, of the commit's
#     PRD.md (its blob, read as a file of that content outside the project). Reads the file's content, there or not, and for a path
#     inside the project (not absolute, not ../) the staged copy at that path from the top, which eol.sh's test reads; code prd.sh,
#     eol.sh, lib/wsl.sh. `sed -n '/^PRD=/,/^  exit 0/p' checks/prd.sh` (to the --effective branch's exit): "$PRD", eol.sh and lib/wsl.sh
#     beside it alone; `grep -n 'git \|"\$f"' checks/eol.sh` (crlf): the file and `git show ":$f"`
#   stages   the stage table of the folder it is asked in, every stage at once: stages.sh table's item, obl, err, nstages and lowstage
#     lines (load work, resolve), read by stages.sh scope, stage-of, counts and check --work, planner.sh's load and close-candidate.sh
#     (mscope gives scope's lines from it). Reads STAGES.md, PRD.md and INVENTORY.md there, there or not, and their staged copies
#     (eol.sh's test, as above); code stages.sh, prd.sh, eol.sh, lib.sh, lib/wsl.sh. `grep -n 'src work\|"\$HERE/' checks/stages.sh`:
#     load reads the three through src, prd.sh the PRD's copy, eol.sh the three; resolve reads $T alone. HEAD's PRD.md is read by the
#     court's index reading alone (stages.sh check, msg), which reads no kept table
#   inventory, plan   planner.sh's inventory rows and its pass (its rows, steps, teams, lanes, notes and flags), worked out there through
#     mkept, what each reads named beside it (planner.sh minv, pmat)
#   inputs [<step>]   writer.sh inputs <step> --hash, every step of the recorded plan at once (writer.sh inputs --hash-all, `<step> TAB
#     <hash>` a line), or the one step's hash; what it reads is named beside writer.sh inputs --key, which prints it
#   impact <commit>   (call-cost part 6) inventory.sh impact --base <commit> --tickets --detail, next.sh pending's: what a change of the
#     spec since the commit reaches. Reads the commit's INVENTORY.md, PRD.md and design/ (its archive), the working tree's INVENTORY.md
#     and PRD.md and their staged copies (eol.sh's test) and the design/ folder's *.html and tokens.css by name and content; code
#     inventory.sh, prd.sh, eol.sh, lib/wsl.sh, and the project's checks/prd.sh, eol.sh and lib/wsl.sh (impact runs its prd.sh when there is one). `sed -n
#     '/^if \[ "${1:-}" = impact \]/,/^fi$/p' checks/inventory.sh` with imlooks and imdes above it: the files named and
#     .vid/decide/state and .vid/tw/handed, which give its `state` lines alone, never printed under --detail
# mdir: VIDM_DIR, named once and exported, so a script beneath keeps in the same folder wherever it runs (a worktree's in the common git
# folder: the keys are content, so worktrees share it); 1 with VIDM_OFF, or outside a
# repository with none named
mdir() { [ -z "${VIDM_OFF:-}" ] || return 1; [ -z "${VIDM_DIR:-}" ] || return 0
  _mdg=$(git rev-parse --git-common-dir 2>/dev/null) && _mdg=$(cd "$_mdg" && pwd -P) && mkdir -p "$_mdg/vid-cache/spec-model" 2>/dev/null || return 1
  VIDM_DIR=$_mdg/vid-cache/spec-model; export VIDM_DIR; }
# mfiles <file>…: the files' content, a `file` or `none` line each, then each one there's blob (one git process; whole paths, as git
# hash-object reads a relative one from the repository's top). Names are not printed: a key is content, never a name
# (raw bytes, --no-filters: a project's *.md eol=lf rule would read a CR LF copy as its LF one, which eol.sh refuses)
mfiles() { _mfl=''; for _mfa; do if [ -f "$_mfa" ]; then echo file; case $_mfa in /*) ;; *) _mfa=$PWD/$_mfa ;; esac; _mfl="$_mfl$_mfa
"; else echo none; fi; done; [ -z "$_mfl" ] || printf '%s' "$_mfl" | git hash-object --no-filters --stdin-paths; }
# mcode <script>…: the code key's lines, each script beside this file, as mfiles gives it
mcode() { for _mca; do set -- "$@" "$HERE/$_mca"; shift; done; mfiles "$@"; }
# mstaged <file>…: the staged copy of each file named inside the project, from the repository's top (git ls-files -s), as eol.sh's test
# reads it at ":<file>"; nothing outside a repository
mstaged() { for _msa; do case $_msa in /*|../*) ;; *) set -- "$@" ":(top)${_msa#./}" ;; esac; shift; done
  [ $# -eq 0 ] || git ls-files -s --full-name -- "$@" 2>/dev/null || :; }
# mkept <part> <key> out|files <command> [<arg>…]: the keep. out: what the command prints is the part, printed here; files: the files the
# command leaves in the folder MKF (the caller's, empty before) are the part, kept as one tar and laid back in MKF. The command runs in a
# subshell, so a part worked out inside another's leaves the outer one's names as they were, and with -e set (a function of a set -eu
# script stops at its first failing command, as it did called plainly; so mkept is never called where -e is ignored, as in an if, for
# a function of the caller's). With no key, or no keep's folder, the command as it is. A part worked out is counted (VID_COUNT_D)
# and runs with VIDM_IN naming the part, so the counters see each start beneath it as part of the one derivation
mkept() { _mkp=$1; _mkk=$2; _mkm=$3; shift 3; _mke=''
  if [ -n "$_mkk" ] && mdir; then _mke=$VIDM_DIR/$_mkp/$_mkk
    if [ -f "$_mke" ]; then if [ "$_mkm" = out ]; then cat "$_mke" && return 0; elif tar xf "$_mke" -C "$MKF" 2>/dev/null; then return 0; fi; fi
    mkdir -p "$VIDM_DIR/$_mkp" 2>/dev/null || _mke=''; fi
  [ -z "${VID_COUNT_D:-}" ] || printf 'model %s %.12s\n' "$_mkp" "${_mkk:-none}" >> "$VID_COUNT_D"
  _mko=$-; set +e
  [ -z "$_mke" ] || _mkw=$(mktemp "$VIDM_DIR/$_mkp/.w.XXXXXX" 2>/dev/null) || _mke=''   # a keep that cannot be written is no keep (INIT-FIXES-5 F5)
  if [ -z "$_mke" ]; then ( set -e; VIDM_IN=$_mkp; export VIDM_IN; "$@" ); _mkr=$?
  else
    if [ "$_mkm" = out ]; then ( set -e; VIDM_IN=$_mkp; export VIDM_IN; "$@" ) > "$_mkw" 2> "$_mkw.e"; _mkr=$?; cat "$_mkw"; [ ! -s "$_mkw.e" ] || cat "$_mkw.e" >&2
      if [ "$_mkr" = 0 ] && [ ! -s "$_mkw.e" ]; then mv -f "$_mkw" "$_mke" 2>/dev/null; fi; rm -f "$_mkw" "$_mkw.e"
    else ( set -e; VIDM_IN=$_mkp; export VIDM_IN; "$@" ); _mkr=$?; if [ "$_mkr" = 0 ] && tar cf "$_mkw" -C "$MKF" . 2>/dev/null; then mv -f "$_mkw" "$_mke" 2>/dev/null; fi; rm -f "$_mkw"; fi
    mprune "$VIDM_DIR/$_mkp"; fi
  case $_mko in *e*) set -e ;; esac; return "$_mkr"; }
# mprune <part's folder>: its newest 64 entries kept, the older removed, and a scratch file a run that died left, after an hour
mprune() { if [ "$(ls "$1" | wc -l)" -gt 64 ]; then ls -t "$1" | sed '1,64d' | while IFS= read -r _mpx; do rm -f "$1/$_mpx"; done; fi
  find "$1" -name '.w.*' -mmin +60 -exec rm -f {} + 2>/dev/null || :; }
# the workers: mw_stages, the stage table, stages.sh table in a process of its own; mw_prdc <commit>, prd.sh
# --effective of the commit's PRD.md, written to a file outside the project first (none when the commit has none: prd.sh reads a
# missing file as no PRD)
mw_stages() { sh "$HERE/stages.sh" table; }
mw_prdc() { _mwf=$(mktemp); git show "$1:PRD.md" > "$_mwf" 2>/dev/null || rm -f "$_mwf"; _mwr=0; sh "$HERE/prd.sh" --effective "$_mwf" || _mwr=$?; rm -f "$_mwf"; return "$_mwr"; }
model() { _mpt=${1:-}; [ $# -eq 0 ] || shift; _mpk=''
  case $_mpt in
    prd) _mpa=${1:-PRD.md}
      if [ -f "$_mpa" ] || [ -z "${1:-}" ] || ! _mpc=$(git rev-parse -q --verify "$_mpa^{commit}" 2>/dev/null); then
        ! mdir || _mpk=$({ echo 'model prd 1'; mcode prd.sh eol.sh lib/wsl.sh; mfiles "$_mpa"; mstaged "$_mpa"; } | git hash-object --stdin) || _mpk=''
        mkept prd "$_mpk" out sh "$HERE/prd.sh" --effective "$_mpa"
      else ! mdir || _mpk=$({ echo 'model prd 1'; mcode prd.sh eol.sh lib/wsl.sh; if _mpb=$(git rev-parse -q --verify "$_mpc:PRD.md" 2>/dev/null); then echo file; echo "$_mpb"; else echo none; fi; } | git hash-object --stdin) || _mpk=''
        mkept prd "$_mpk" out mw_prdc "$_mpc"; fi ;;
    stages) ! mdir || _mpk=$({ echo 'model stages 1'; mcode stages.sh prd.sh eol.sh lib.sh lib/wsl.sh; mfiles STAGES.md PRD.md INVENTORY.md; mstaged STAGES.md PRD.md INVENTORY.md; } | git hash-object --stdin) || _mpk=''
      mkept stages "$_mpk" out mw_stages ;;
    inputs) if mdir && _mpm=$(sh "$HERE/writer.sh" inputs --key 2>/dev/null) && [ -n "$_mpm" ]; then
        _mpk=$({ echo 'model inputs 1'; mcode writer.sh lib.sh prd.sh eol.sh lib/wsl.sh; printf '%s\n' "$_mpm"; } | git hash-object --stdin) || _mpk=''; fi
      if [ -n "${1:-}" ]; then _mps=$1; mkept inputs "$_mpk" out sh "$HERE/writer.sh" inputs --hash-all | awk -F'\t' -v s="$_mps" '$1 == s { print $2 }'
      else mkept inputs "$_mpk" out sh "$HERE/writer.sh" inputs --hash-all; fi ;;
    impact) _mpb=$(git rev-parse -q --verify "${1:-HEAD}^{commit}" 2>/dev/null) || _mpb=''
      if [ -n "$_mpb" ] && mdir; then _mpk=$({ echo 'model impact 1'; echo "$_mpb"; mcode inventory.sh prd.sh eol.sh lib/wsl.sh; mfiles checks/prd.sh checks/eol.sh checks/lib/wsl.sh INVENTORY.md PRD.md; mstaged INVENTORY.md PRD.md
          if [ -d design ]; then find design -type f \( -name '*.html' -o -name tokens.css \) 2>/dev/null | LC_ALL=C sort > "${T:-/tmp}/.mpd.$$"; cat "${T:-/tmp}/.mpd.$$"
            [ ! -s "${T:-/tmp}/.mpd.$$" ] || git hash-object --no-filters --stdin-paths < "${T:-/tmp}/.mpd.$$"; rm -f "${T:-/tmp}/.mpd.$$"; else echo 'no design'; fi; } | git hash-object --stdin) || _mpk=''; fi
      mkept impact "$_mpk" out sh "$HERE/inventory.sh" impact --base "${1:-HEAD}" --tickets --detail ;;
    *) echo "ViD model: no part ${_mpt:-(none)} — prd, stages, inputs or impact (planner.sh works out inventory and plan)" >&2; return 2 ;;
  esac; }
# mscope <table> <N> [--reqs]: stages.sh scope --upto <N> [--reqs]'s lines from a stage table (model stages): the obligations of the
# stages up to N in the inventory's order, then, with --reqs, the PRD items (REQ, INV) of those stages
mscope() { awk -v n="$2" -v r="${3:-}" '$1 == "obl" && $3 != "later" && $3 + 0 <= n { print $2; next }
  r == "--reqs" && $1 == "item" && $3 != "later" && $3 != "-" && $3 + 0 <= n && ($2 ~ /^(REQ|INV)-/) { I[++ni] = $2 } END { for (i = 1; i <= ni; i++) print I[i] }' "$1"; }
# meach <table> <stages file>: for each stage the file names (`<N> TAB …` a line), in its order, mscope <table> <N> --reqs's lines, each
# followed by a space and N, as planner.sh's load had them from stages.sh scope run once a stage
meach() { awk -v SF="$2" 'BEGIN { while ((getline l < SF) > 0) { split(l, a, "\t"); K[++nk] = a[1] } } { L[++nl] = $0 }
  END { for (k = 1; k <= nk; k++) { n = K[k]; ni = 0
      for (i = 1; i <= nl; i++) { split(L[i], f, " "); if (f[1] == "obl" && f[3] != "later" && f[3] + 0 <= n + 0) print f[2] " " n
        else if (f[1] == "item" && f[3] != "later" && f[3] != "-" && f[3] + 0 <= n + 0 && f[2] ~ /^(REQ|INV)-/) I[++ni] = f[2] }
      for (i = 1; i <= ni; i++) print I[i] " " n } }' "$1"; }
# lstab <file> <the scope's arguments…>: the stage table (model stages, in the current folder) into <file> whole; a table that cannot be
# worked out is refused as lread refuses the stage scope, in the words of the scope each reader ran before: `ViD <script>: refused — the
# stage scope cannot be read (checks/stages.sh scope <the arguments>): <its first error line>`, and 1. mustab: the same, then the script
# stops, as mustread
lstab() { _lf=$1; shift; if model stages > "$_lf" 2> "$_lf.err"; then rm -f "$_lf.err"; return 0; fi
  _le=$(grep -v '^[[:space:]]*$' "$_lf.err" 2>/dev/null | head -n 1); _la=$(printf ' %s' "$@")
  echo "ViD $(basename "$0" .sh): refused — the stage scope cannot be read (checks/stages.sh scope$_la): ${_le:-it failed with no message}" >&2; rm -f "$_lf" "$_lf.err"; return 1; }
mustab() { lstab "$@" || { kill -s USR1 $$ 2>/dev/null; exit 1; }; }
# radef (the testing strategy, part L): rule A's default from an INVENTORY.md on stdin, the unproven rows open at once: 120 where more than half of the
# inventory's ROW- lines carry `cases:`, so that each shows more at once; 60 for any other. .vid/budget's unverified-rows= overrides it
radef() { awk '/^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } b && /^[ \t]*ROW-[0-9]/ { n++; if ($0 ~ /[|][ \t]*cases:/) c++ } END { print (2 * c > n ? 120 : 60) }'; }
# tkw <n> (the testing strategy, part K): ticket n's text for a reader of its rows: the ticket as published or last amended and, while a note is its
# newest writing (GitHub auto), its regression rows as that note tells them: a row a line of *Also shown here* brought in, or left with. One the note leaves to
# the closes and the ticket ran alone (red since) stands there. Every
# other change of that list the team is told at the next amendment alone, so it waits for it. So too the Faulted rows lines that name cases (SPEC-DETAIL-SPEC.md, R8),
# which the note tells (faultnews)
tkw() { _tw=.vid/tw/out/issue-$1.md; _tn=.vid/tw/out/noted-$1.md
  if [ ! -f "$_tn" ] || [ "$(awk -v n="$1" '($1 == "published" || $1 == "amended" || $1 == "noted") && $2 == n { k = $1 } END { print k }' .vid/tw/log 2>/dev/null)" != noted ]; then cat "$_tw"; return; fi
  faultnews "$_tw" "$_tn" | awk 'function addf(   i) { for (i = 1; i <= m; i++) if (!(E[i] in Q)) { Q[E[i]] = 1; print NF1[E[i]] } }
    function add(   i) { for (i = 1; i <= n; i++) if ((O[i] in R) && !(O[i] in S)) { S[O[i]] = 1; print "- " O[i] } }
    function addl(   i) { for (i = 1; i <= d; i++) if (!(D[i] in P)) print "- " D[i]; if (d) print ""; d = 0 }
    FILENAME == "-" { E[++m] = substr($2, 1, length($2) - 1); NF1[E[m]] = $0; next }
    FNR == 1 { f++; s = p = "" } /^## / { if (f == 2 && s == "Faulted rows" && m) { addf(); print "" } if (f == 2 && s == "Regression rows") { add(); print "" } if (f == 2 && s == "Left to the closes") addl(); s = substr($0, 4); p = "" } s == "Read this first" && /^\*[A-Z].*\*$/ { p = $0 } { a = (p == "*Also shown here*" && /^- [A-Z]+-[0-9]+ /); g = (s == "Regression rows" && /^- [A-Z]+-[0-9]/); c = (s == "Left to the closes" && /^- [A-Z]+-[0-9]/) }
    f == 1 { if (a) O[++n] = $2; if (g) R[$2] = 1; if (c) C[$2] = 1; next } a { B[$2] = 1 } c { P[$2] = 1 } g { if (($2 in B) && !($2 in R)) { if ($2 in C) D[++d] = $2; next } S[$2] = 1 } f == 2 && s == "Faulted rows" && /^- [A-Z]+-[0-9]/ { i = substr($2, 1, length($2) - 1); if (i in NF1) { if (!(i in Q)) print NF1[i]; Q[i] = 1; next } } { print } END { if (f == 2 && s == "Faulted rows") addf(); if (f == 2 && s == "Regression rows") add(); if (f == 2 && s == "Left to the closes") addl() }' - "$_tn" "$_tw"; }
# faultnews <a ticket's writing> <a newer one>: the newer one's Faulted rows lines that name cases, or whose row's did before, and are not the same words there
faultnews() { awk '/^## / { s = ($0 == "## Faulted rows") } FNR == 1 { f++ } !s || !/^- [A-Z]+-[0-9]+: / { next } { c = ($0 ~ /: a break for each of its cases [[]/) } f == 1 { O[$2] = $0; C[$2] = c; next } (c || C[$2]) && O[$2] != $0' "$1" "$2"; }
# tkrows [<file>]: every row a ticket's text (tkw's, on stdin) names for a run, a line each: its own, its regression rows and the older tests it
# leaves to the closes. The one reader of the three closes (the step's, the stage's full run, a deployed site's), so that none misses a section alone
tkrows() { awk '/^## / { x = substr($0, 4); next } x == "Rows" && /^> / { split(substr($0, 3), a, "|"); i = a[1]; gsub(/[ \t]/, "", i); if (i !~ /^[A-Z]+-[0-9]/) { i = a[2]; gsub(/[ \t]/, "", i) } print i }
    (x == "Regression rows" || x == "Left to the closes") && /^- [A-Z]+-[0-9]/ { print $2 }' "$@"; }
# run as a script, never when loaded: `sh checks/lib.sh model <part> [<file or commit>]`
case ${0##*/} in lib.sh) if [ "${1:-}" = model ]; then HERE=$(cd "$(dirname "$0")" && pwd); shift; model "$@"; exit $?; fi ;; esac
