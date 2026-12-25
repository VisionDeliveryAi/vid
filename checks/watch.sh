#!/bin/sh
# Purpose: ENGINEERS-WATCH EW-1 to EW-3 and EW-6's file — the engineers' watch loop's one script, run in an engineer's watch folder
# (never in a ViD project, never by ViD's round). It reads GitHub with gh and git alone: the registry issue, the board, every ticket and
# its comments, the pull requests that name a ticket with their commits and comments, the watch issues with theirs (each list and each
# issue's comments paged whole), a bare fetch into .vid-watch/code.git of the code repository's vid-results/* branches, this DevAgent's
# notes branch and the export's main, from which it reads the reports' own files (results.txt, grade.txt, sorted.txt, report.txt,
# staging.txt), the notes' records (agents.txt, known-limits.txt, dm-report.txt, live.txt, runs.txt, tickets/<n>.txt) and the export's DECISIONS.md and
# TEST-DIFFERENCES.md, and no other file: never a file of the code, never a probe's script. It posts only the engineer's own forms (EW-3).
# serves: tickets (ENGINEERS-WATCH: both GitHub modes, an engineer's watch folder)
# Usage, in the watch folder (watch-note.txt: repo:, login:, devagent:, environment:):
#   refresh                       EW-1: read GitHub whole into .vid-watch/read, then build the cards (.vid-watch/cards) and the console's
#                                 file (.vid-watch/console.json, written whole by a rename); prints `as of <UTC>` and one line of counts,
#                                 and `board unread — <why>` when the board cannot be read (the file's board is then null). LIVE-PANELS §5:
#                                 an issue's comments are read again only where it changed, all of them once in 24 hours; a report once a commit.
#                                 A read stopped part way goes on where it was at the next (.vid-watch/part/).
#                                 §7: one at a time with every other rebuild and views (.vid-watch/views.lock), waiting up to 3 minutes
#   list [--family <f>] [--flag <k>] [--module <m>] [--stage <N>] [--who <w>] [--new] [--size <s>] [--all]
#                                 the ranked cards, a line each: `<rank>. <id> | <family> | flags <n,…|-> | <module|-> | <size> |
#                                 <checked> | <what>` (an agent's reading `<n>*`); scoped to the engineer's modules and DevAgent, with
#                                 flags 1, 2 and 4 on every list (--all: every card); a card logged fine or raised leaves every list
#                                 until it changes
#   card <id>                     one card, a field a line, `not found` where its source has none
#   trace <card | commit | ROW | REQ | step>, reach <card | step | module>      EW-2 (watch-trace)
#   check <file>                  EW-3: a finding's form, a line a field, `✓ <field>` or `✗ <field> — <what to change>`; exit 1 on any ✗
#   post checked <id>… fine|doubt|raised [#<n>] "<one line>"     one comment on the engineer's log for the current stage, a line an id
#   post probe <id> <file> [--on #<n>]      the probe comment, its form checked (never its script), on the log or the finding named
#   post finding <file>           one watch issue, once check passes
#   post decision <ticket> "<what>" "<why>" EN: decision on the ticket's pull request (or the ticket while it has none), only on an open
#                                 ticket the watch note's DevAgent holds, for its engineer, and never with the board's mode: manual
#   mark <id> flag 9|10|11 "<why>", mark <id> size read|probe|real, unrecorded <p> "<what>"
#                                 the engineer's agent's readings, kept in .vid-watch/readings alone (never posted); cards rebuilt.
#                                 LIVE-PANELS §7: the posts, mark, unrecorded and form say their line first, then rebuild; a rebuild that could not
#                                 run is the note `the cards were not made again (<why>); the next refresh makes them`, and exit 0
#   form <id> <fields file>       the finding form's draft and its check marks into the console's file (EW-6)
#   views [--every <seconds>] [--only <token>] [--kept]
#                                 BL2-1 D3: in ViD's folder .vid/face/devagents/ (its watch note holds repo: alone), every registered
#                                 DevAgent's view from GitHub alone, <token>.json each; prints `views <n> as of <UTC>`, `views unchanged`
#                                 (nothing moved, or read within --every, or another views holds the lock), or `views unread — <why>`, exit 1.
#                                 LIVE-PANELS §5: --only builds that DevAgent's view alone (a DevAgent's own, in its work folder's view/); a
#                                 posted view's branch, vid-dev/view-*, moves nothing; --kept leaves the 24 hours' whole read to a later call
set -u
VIEWS=''; ONLY=''; KEPT=''; AGAIN=''
die() { printf 'ViD watch: %s\n' "$*" >&2; exit 1; }
[ ! -e .vid ] && [ ! -e PRD.md ] || die 'refused — this folder holds .vid or PRD.md, a ViD project: run in your watch folder'
NOTE=watch-note.txt; [ -f "$NOTE" ] || die "no $NOTE here: the watch folder holds repo:, login:, devagent: and environment: lines"
nv() { sed -n "s/^$1:[[:space:]]*//p" "$NOTE" | head -n 1 | sed 's/[[:space:]]*$//'; }
REPO=$(nv repo); LOGIN=$(nv login); DEV=$(nv devagent); ENVW=$(nv environment)
[ -n "$REPO" ] && { [ -n "$LOGIN" ] || [ "${1:-}" = views ]; } || die "$NOTE names no repo: or no login:"
W=.vid-watch; RD=$W/read; mkdir -p "$W"
# 0.26.12.12.0 (PH-1): every gh call, and git's ls-remote and fetch, with a time limit (net.sh beside this file): past it the call and what it
# started are stopped and the caller's own words follow, the last read kept. git's limits are net.sh's (120 s and 600 s, one more try); gh's
# 300 s, gh repo view's 60 s, never a second try, as a post may have landed. A stop is said on this script's standard error, and as the
# call's own words, so `could not be read: <why>` names it (a post's words go to standard error already). VID_NET_GH, VID_NET_SIGN: the self-test's
NETN='ViD watch'; . "$(cd "$(dirname "$0")" && pwd)/net.sh"
net_say() { echo "$NETN: $1" >&9; case "$net_w|$1" in 'gh issue '*|'gh pr comment|'*|*'; trying once more') ;; *) echo "$1" >&2 ;; esac; }
gh() { ( case "${1:-} ${2:-}" in 'repo view') NET_L=${VID_NET_SIGN:-60} ;; *) NET_L=${VID_NET_GH:-300} ;; esac; NET_R1=1
  case ${1:-} in api) _gl='gh api' ;; *) _gl="gh ${1:-} ${2:-}" ;; esac; net_call "$_gl" short command gh "$@" ); }
G() { git --git-dir="$W/code.git" "$@"; }
# call-cost part 8 (§8.2, §5.6): every gh call of this script through ghw, a line `gh <command> <sub>` in the call's count when ViD's call
# names its folder (VID_CALL_DIR, next-page.sh's devagents), as github.sh's ghc counts; none outside a ViD call
WCF=''; [ -z "${VID_CALL_DIR:-}" ] || [ ! -d "$VID_CALL_DIR" ] || WCF=$VID_CALL_DIR
ghw() { [ -z "$WCF" ] || printf 'gh %s %s\n' "$1" "${2:-}" >> "$WCF/count" 2>/dev/null || :; gh "$@"; }
enc() { printf '%s' "$1" | sed 's/%/%25/g; s/:/%3A/g; s/ /%20/g; s/,/%2C/g'; }
utc() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
# the reads' queries: an issue (REST), its comments (REST), the pull requests with their commits; a body's newlines as \036, one line a record
QI1='[.number, .state, (.user.login // "-"), ([.labels[].name] | join(",")), (if .pull_request then "pr" else "issue" end), (.updated_at // ""), ((.title // "") | gsub("[\t\r\n]"; " ")), ((.body // "") | gsub("\r"; "") | gsub("\t"; " ") | gsub("\n"; "\u001e"))] | map(tostring) | join("\t")'
QI=".[] | $QI1"
QC='.[] | [(.user.login // "-"), (.created_at // ""), (.html_url // ""), ((.body // "") | gsub("\r"; "") | gsub("\t"; " ") | gsub("\n"; "\u001e"))] | join("\t")'
QP='.[] | ["pr", .number, .state, .headRefOid, (.mergeCommit.oid // "-"), (.updatedAt // ""), "", ((.body // "") | gsub("\r"; "") | gsub("\t"; " ") | gsub("\n"; "\u001e"))] | map(tostring) | join("\t")'
# one pull request's commits, read on its own: GitHub refuses a list whose commits, with their authors, pass its node limit
QPC='. as $p | (.commits // [])[] | ["commit", $p.number, .oid, (.committedDate // ""), (((.messageHeadline // "") + "\n\n" + (.messageBody // "")) | gsub("\r"; "") | gsub("\t"; " ") | gsub("\n"; "\u001e"))] | map(tostring) | join("\t")'
SQ='.[] | [.number, .state, .title, ([.assignees[].login] | join(","))] | @tsv'
# EW-1 the read: into $W/read.new, kept only when whole ($W/read replaced by a rename); a read that fails keeps the last one and says why
fl1() { awk -F'\t' '{ split($8, a, "\036"); print a[1] }'; }
# notesof <notes branch>: its records, `<file> TAB <line>` (a line's tabs as \037), each its last 400 lines but runs.txt whole (BL2-1
# D2: the runs' minutes are summed from its every line); live.txt and runs.txt, what DevAgent posts of its own machine (BL2-1 D1)
notesof() { for f in agents.txt known-limits.txt dm-report.txt live.txt runs.txt $(G ls-tree --name-only "$1" tickets/ | grep -E '^tickets/[0-9]+\.txt$'); do G cat-file -e "$1:$f" 2>/dev/null || continue
    if [ "$f" = runs.txt ]; then G show "$1:$f" | tr -d '\r'; else G show "$1:$f" | tr -d '\r' | tail -n 400; fi | awk -v f="$f" '{ gsub(/\t/, "\037"); print f "\t" $0 }'; done; }
# wsubs (call-cost part 8, §8.2 and §5.1): in GitHub manual, each ticket's sub-issues, `<sub-issue> TAB <ticket>` in $N/subs: 100 tickets a
# GraphQL query, each its own alias, every page (a ticket with more than 100 asked again after its cursor); a query that fails reads its
# tickets not yet read one at a time, as before (the first page each, a failure none)
WSJ='.data.repository | to_entries[] | select(.value != null) | .value as $v | ($v.subIssues.nodes[] | ["S", $v.number, .number] | @tsv), (["P", $v.number, ($v.subIssues.pageInfo.hasNextPage | tostring), ($v.subIssues.pageInfo.endCursor // "")] | @tsv)'
wsubs() { : > "$N/subs"; rm -f "$N"/sc.*; [ -s "$N/tknums" ] || return 0; split -l 100 "$N/tknums" "$N/sc."
  for c in "$N"/sc.*; do awk '{ print $1 "\t" }' "$c" > "$N/sq.todo"
    while [ -s "$N/sq.todo" ]; do
      awk -F'\t' -v O="${REPO%%/*}" -v R="${REPO#*/}" 'BEGIN { printf "query { repository(owner: \"%s\", name: \"%s\") {", O, R }
        { printf " s%s: issue(number: %s) { number subIssues(first: 100%s) { nodes { number } pageInfo { hasNextPage endCursor } } }", $1, $1, ($2 == "" ? "" : ", after: \"" $2 "\"") }
        END { print " } }" }' "$N/sq.todo" > "$N/sq.q"
      if ghw api graphql -F query=@"$N/sq.q" --jq "$WSJ" > "$N/sq.o" 2>/dev/null; then
        tr -d '\r' < "$N/sq.o" | awk -F'\t' '$1 == "S" { print $3 "\t" $2 }' >> "$N/subs"
        tr -d '\r' < "$N/sq.o" | awk -F'\t' '$1 == "P" && $3 == "true" && $4 != "" { print $2 "\t" $4 }' > "$N/sq.next"; mv "$N/sq.next" "$N/sq.todo"
      else awk -F'\t' '$2 == "" { print $1 }' "$N/sq.todo" | while read -r t; do ghw api "repos/$REPO/issues/$t/sub_issues" --jq "$SQ" 2>/dev/null | awk -F'\t' -v t="$t" '{ print $1 "\t" t }'; done >> "$N/subs"; : > "$N/sq.todo"; fi
    done; done; rm -f "$N"/sc.* "$N/sq.todo" "$N/sq.q" "$N/sq.o"; }
# wclos: in GitHub manual, the issues each pull request with no ticket line closes, as GitHub links them, put in its line of $N/pa: 100 pull
# requests a GraphQL query. Not a field of the list above: an older gh does not know it there, and then no pull request is read, in either mode
wclos() { rm -f "$N"/cl.*; awk -F'\t' '$1 == "pr" && $3 != "CLOSED" { split($8, a, "\036"); if (a[1] !~ /^ticket: #[0-9]+/) print $2 }' "$N/pa" > "$N/clq"; : > "$N/clo"
  [ ! -s "$N/clq" ] || split -l 100 "$N/clq" "$N/cl."; for c in "$N"/cl.*; do [ -f "$c" ] || continue
    awk -v O="${REPO%%/*}" -v R="${REPO#*/}" 'BEGIN { printf "query { repository(owner: \"%s\", name: \"%s\") {", O, R } { printf " l%s: pullRequest(number: %s) { number closingIssuesReferences(first: 100) { nodes { number } } }", $1, $1 } END { print " } }" }' "$c" > "$N/clq"
    ghw api graphql -F query=@"$N/clq" --jq '.data.repository[] | select(. != null) | [.number, ([.closingIssuesReferences.nodes[].number | tostring] | join(","))] | @tsv' >> "$N/clo" 2> "$N/err" || return 1; done
  awk -F'\t' -v OFS='\t' 'FILENAME == ARGV[1] { sub(/\r$/, ""); C[$1] = $2; next } $1 == "pr" && ($2 in C) { $7 = C[$2] } { print }' "$N/clo" "$N/pa" > "$N/clp" && mv "$N/clp" "$N/pa"; rm -f "$N"/cl.* "$N/clq" "$N/clo"; }
# keptin <the last read's rows> <order> <rows' key column> <order's key column> [1] (LIVE-PANELS §5): the rows just read ($N/new, of the keys in
# $N/ask) and the last read's of every other key, in the order a whole read writes them: key by key as in <order>; with 1, pull requests'
# commits, each pull request's line first. So a read that asked for less is the whole read's, byte for byte
keptin() { _old=/dev/null; [ ! -f "$1" ] || _old=$1; awk -F'\t' -v c="$3" -v k="$4" -v p="${5:-}" 'FILENAME == ARGV[1] { A[$1] = 1; next }
    FILENAME == ARGV[2] || FILENAME == ARGV[3] { if (FILENAME == ARGV[3] && ($c in A || (p && $1 == "pr"))) next; V[$c, ++K[$c]] = $0; next }
    { if (p) print; for (i = 1; i <= K[$k]; i++) print V[$k, i] }' "$N/ask" "$N/new" "$_old" "$2"; }
# LIVE-PANELS §5: a read that is stopped goes on where it was. What it has of each pull request's commits (p.<n>) and each issue's comments (c.<n>)
# is in .vid-watch/part/, a file each put there whole, `at <the update time it was read at>` and then its rows, until a read is whole; the next
# read takes every one that did not change since, less those of a read begun 24 hours ago (`at`, in seconds). partof <p|c>: those of $N/ask still to
# be read, `<n> TAB <update time>`; with a second argument, the rows of all of them, and a failure where one is missing
PT=$W/part
parted() { P0=$(cat "$PT/at" 2>/dev/null || true); case $P0 in ''|*[!0-9]*) P0=0 ;; esac; [ $(($(date +%s) - P0)) -ge 86400 ] || { [ -z "$AGAIN" ] || rm -f "$PT/c.$AGAIN"; return 0; }
  rm -rf "${PT:?}"; mkdir "$PT" && P0=$(date +%s) && echo "$P0" > "$PT/at" || die "the read's folder $PT could not be made"; }
partof() { awk -F'\t' -v d="$PT/$1." -v o="${2:-}" 'FILENAME == ARGV[1] { U[$1] = $2; next }
    { f = d $1; h = ""; if ((getline h < f) > 0 && h == "at " U[$1]) { if (o) while ((getline h < f) > 0) print h } else if (o) bad = 1; else print $1 "\t" U[$1]; close(f) } END { exit bad }' "$N/upd" "$N/ask"; }
# filesin <`<report> TAB <file>` a line> (LIVE-PANELS §5): git cat-file --batch's answers to them, in their order, as the rows of reports: every report
# through one git, where a git and three programs a file held a large project's first read for minutes. A file's bytes are counted, so its
# text never reads as the next answer; an answer missing at the end is a failure
filesin() { LC_ALL=C tr '\000' ' ' | LC_ALL=C awk -v q="$1" 'BEGIN { while ((getline l < q) > 0) Q[++n] = l }
    !in_ { k++; if ($NF == "missing") next; b = ($2 == "blob"); left = $3 + 0; in_ = 1; next }
    left == 0 { in_ = 0; next }
    { left -= length($0) + 1; if (b) { gsub(/\r/, ""); gsub(/\t/, " "); print Q[k] "\t" $0 } if (left < 0) in_ = 0 } END { exit !(k == n && !in_) }'; }
rdgh() { N=$W/read.new; rm -rf "$N"; mkdir -p "$N"; NOW=$(utc); BWHY=''; parted
  # the registry and the board: by their numbers once found, else one complete paged list of open issues (as dm.sh finds the registry)
  RG=$(cat "$W/registry-number" 2>/dev/null || true); BN=$(cat "$W/board-number" 2>/dev/null || true); : > "$N/rg"; : > "$N/bd"
  if [ -n "$RG" ]; then ghw api "repos/$REPO/issues/$RG" --jq "$QI1" > "$N/rg" 2>/dev/null || : > "$N/rg"
    [ "$(fl1 < "$N/rg")" = 'vid: registry' ] && awk -F'\t' '$2 == "open"' "$N/rg" | grep -q . || { RG=''; : > "$N/rg"; }; fi
  if [ -n "$BN" ]; then ghw api "repos/$REPO/issues/$BN" --jq "$QI1" > "$N/bd" 2>/dev/null || : > "$N/bd"
    [ "$(fl1 < "$N/bd")" = 'vid: watch board' ] && awk -F'\t' '$2 == "open"' "$N/bd" | grep -q . || { BN=''; : > "$N/bd"; }; fi
  if [ -z "$RG" ] || [ -z "$BN" ]; then
    ghw api "repos/$REPO/issues?state=open&per_page=100" --paginate --jq "$QI" > "$N/open" 2> "$N/err" || die "GitHub could not be read (the open issues): $(head -n 1 "$N/err") — the last read is kept"
    [ -n "$RG" ] || { awk -F'\t' '$5 == "issue" { split($8, a, "\036"); if (a[1] == "vid: registry") { print; exit } }' "$N/open" > "$N/rg"; RG=$(cut -f1 "$N/rg"); }
    [ -n "$BN" ] || { awk -F'\t' '$5 == "issue" { split($8, a, "\036"); if (a[1] == "vid: watch board") { print; exit } }' "$N/open" > "$N/bd"; BN=$(cut -f1 "$N/bd"); }
    rm -f "$N/open"; fi
  if [ -n "$RG" ]; then echo "$RG" > "$W/registry-number"; else rm -f "$W/registry-number"; fi
  if [ -n "$BN" ]; then echo "$BN" > "$W/board-number"; else rm -f "$W/board-number"; BWHY='no open issue of the code repository begins vid: watch board'; fi
  PFX=$(awk -F'\t' '{ n = split($8, a, "\036"); for (i = 1; i <= n; i++) if (a[i] ~ /^labels-prefix:/) { x = a[i]; sub(/^labels-prefix:[ \t]*/, "", x); sub(/[ \t]+$/, "", x); print x; exit } }' "$N/rg" "$N/bd" | head -n 1)
  BL() { awk -F'\t' -v k="$1" '{ n = split($8, a, "\036"); for (i = 1; i <= n; i++) if (index(a[i], k ": ") == 1) { print substr(a[i], length(k) + 3); exit } }' "$N/bd"; }
  MODE=$(BL mode); SPEC=$(BL spec)
  # the tickets and the watch issues, open and closed, each list paged whole
  ghw api "repos/$REPO/issues?labels=$(enc "${PFX}ticket")&state=all&per_page=100" --paginate --jq "$QI" > "$N/tk" 2> "$N/err" || die "GitHub could not be read (the tickets): $(head -n 1 "$N/err") — the last read is kept"
  ghw api "repos/$REPO/issues?labels=$(enc "${PFX}watch")&state=all&per_page=100" --paginate --jq "$QI" > "$N/wt" 2> "$N/err" || die "GitHub could not be read (the watch issues): $(head -n 1 "$N/err") — the last read is kept"
  # the pull requests: open and merged ones whose description begins ticket: #, their commits read below (in GitHub manual also those that
  # close a ticket or one of its sub-issues, by GitHub's closing references, as review.sh finds them; subs, each sub-issue and its ticket)
  ghw pr list -R "$REPO" --state all --limit 1000 --json number,state,body,headRefOid,mergeCommit,updatedAt --jq "$QP" > "$N/pa" 2> "$N/err" || die "GitHub could not be read (the pull requests): $(head -n 1 "$N/err") — the last read is kept"
  awk -F'\t' '$1 == "issue" || $5 == "issue"' "$N/tk" | cut -f1 > "$N/tknums"
  if [ "$MODE" = manual ]; then wsubs; wclos || die "GitHub could not be read (the issues the pull requests close): $(head -n 1 "$N/err") — the last read is kept"; else : > "$N/subs"; fi
  awk -F'\t' -v M="$MODE" 'FILENAME == ARGV[1] { K[$1] = 1; next } FILENAME == ARGV[2] { K[$1] = 1; next }
    $1 == "pr" { split($8, a, "\036"); ok = (a[1] ~ /^ticket: #[0-9]+/); if (!ok && M == "manual") { n = split($7, c, ","); for (i = 1; i <= n; i++) if (c[i] in K) ok = 1 }
      if (ok && $3 != "CLOSED") print }' "$N/tknums" "$N/subs" "$N/pa" > "$N/prs"; rm -f "$N/pa"
  { awk -F'\t' '$5 == "issue" { print "ticket\t" $0 }' "$N/tk"; awk -F'\t' '$5 == "issue" { print "watch\t" $0 }' "$N/wt"
    sed 's/^/registry	/' "$N/rg"; sed 's/^/board	/' "$N/bd"; } > "$N/issues"
  # every ticket's, pull request's and watch issue's comments, paged whole
  # BL2-1 D3.3, LIVE-PANELS §5: only the comments of what changed since the last read (each one's updated_at), and of the issue just posted
  # on (AGAIN), are read again; every comment at the folder's first read, and again once 24 hours passed (not with views --kept): 200 issues a
  # read, by number, `cpos` the last one, so that no read of a large project outlasts its caller's limit; cfull is when the last of them was
  { awk -F'\t' '$5 == "issue" { print $1 "\t" $6 }' "$N/tk"; awk -F'\t' '$1 == "pr" { print $2 "\t" $6 }' "$N/prs"; awk -F'\t' '$5 == "issue" { print $1 "\t" $6 }' "$N/wt"; } > "$N/upd"
  CFA=$(cat "$RD/cfull" 2>/dev/null || echo 0); case $CFA in ''|*[!0-9]*) CFA=0 ;; esac; EPN=$(date +%s); CWH=''; CSW=''
  if [ ! -f "$RD/upd" ] || [ ! -f "$RD/comments" ]; then CWH=1; CFA=$P0; elif [ -z "$KEPT" ] && [ $((EPN - CFA)) -ge 86400 ]; then CSW=1; elif [ -f "$RD/cpos" ]; then cp "$RD/cpos" "$N/cpos"; fi
  if [ -f "$RD/upd" ] && [ -f "$RD/prs" ]; then awk -F'\t' 'FILENAME == ARGV[1] { O[$0] = 1; next } !($0 in O) { print $1 }' "$RD/upd" "$N/upd" > "$N/chg"; else cut -f1 "$N/upd" > "$N/chg"; fi
  # each kept pull request's commits, one pull request a read, read again only when its update time changed since the last read (in
  # views and refresh alike); otherwise the commits the last read kept, each after its pull request's line
  awk -F'\t' 'FILENAME == ARGV[1] { C[$1] = 1; next } $2 in C { print $2 }' "$N/chg" "$N/prs" > "$N/ask"; partof p > "$N/todo"
  while IFS='	' read -r n u; do { echo "at $u"
    ghw pr view "$n" -R "$REPO" --json number,commits --jq "$QPC" 2> "$N/err"; } > "$PT/new" || die "GitHub could not be read (the commits of pull request #$n): $(head -n 1 "$N/err") — the last read is kept"
    mv "$PT/new" "$PT/p.$n"; done < "$N/todo"; partof p 1 > "$N/new" || die 'the commits read could not be kept — the last read is kept'; keptin "$RD/prs" "$N/prs" 2 2 1 > "$N/prc"; mv "$N/prc" "$N/prs"
  { cat "$N/tknums"; awk -F'\t' '$1 == "pr" { print $2 }' "$N/prs"; awk -F'\t' '$5 == "issue" { print $1 }' "$N/wt"; } | awk '!S[$0]++' > "$N/nums"
  : > "$N/swp"; if [ -n "$CSW" ]; then sort -n "$N/nums" | awk -v p="$(cat "$RD/cpos" 2>/dev/null || echo 0)" '$1 > p + 0' > "$N/left"; head -n 200 "$N/left" > "$N/swp"
    if [ "$(wc -l < "$N/left")" -gt 200 ]; then tail -n 1 "$N/swp" > "$N/cpos"; else CFA=$EPN; fi; rm -f "$N/left"; fi; echo "$CFA" > "$N/cfull"
  awk -F'\t' -v w="$CWH" -v a="$AGAIN" 'FILENAME == ARGV[1] || FILENAME == ARGV[2] { C[$1] = 1; next } w || $1 in C || $1 == a' "$N/chg" "$N/swp" "$N/nums" > "$N/ask"; partof c > "$N/todo"
  while IFS='	' read -r n u; do
    ghw api "repos/$REPO/issues/$n/comments" --paginate --jq "$QC" > "$N/c1" 2> "$N/err" || die "GitHub could not be read (the comments of #$n): $(head -n 1 "$N/err") — the last read is kept"
    awk -v n="$n" -v u="$u" 'BEGIN { print "at " u } { print n "\t" NR "\t" $0 }' "$N/c1" > "$PT/new" && mv "$PT/new" "$PT/c.$n" || die "the comments of #$n could not be kept — the last read is kept"; done < "$N/todo"
  partof c 1 > "$N/new" || die 'the comments read could not be kept — the last read is kept'; keptin "$RD/comments" "$N/nums" 1 1 > "$N/comments"; rm -f "$N/c1" "$N/tk" "$N/wt" "$N/err" "$N/nums" "$N/chg" "$N/swp" "$N/todo"
  # the code repository's reports and this DevAgent's notes, and the export's main: a bare fetch, no checkout
  TOK=$(awk -F'\t' -v d="$DEV" '{ n = split($8, a, "\036"); for (i = 1; i <= n; i++) if (a[i] ~ /^devagent: /) { m = split(a[i], f, / [|] /); nm = f[1]; sub(/^devagent: */, "", nm)
      if (nm != d) continue; for (j = 2; j <= m; j++) if (f[j] ~ /^token: /) { print substr(f[j], 8); exit } } }' "$N/rg")
  ENG=$(awk -F'\t' -v d="$DEV" '{ n = split($8, a, "\036"); for (i = 1; i <= n; i++) if (a[i] ~ /^devagent: /) { m = split(a[i], f, / [|] /); nm = f[1]; sub(/^devagent: */, "", nm)
      if (nm != d) continue; for (j = 2; j <= m; j++) if (f[j] ~ /^engineer: /) { print substr(f[j], 11); exit } } }' "$N/rg")
  if [ -n "$TOK" ]; then NB=refs/heads/vid-dev/notes-$TOK; else NB=refs/heads/vid-dev/notes; fi
  SR=${SPEC%% *}; SP=${SPEC#* }; [ "$SP" != "$SPEC" ] || SP=-; [ "$SP" != - ] || SP=''
  if [ -n "$VIEWS" ]; then U=$VU; else U=$(ghw repo view "$REPO" --json url --jq .url 2> "$N/err") && [ -n "$U" ] || die "the code repository's address could not be read: $(head -n 1 "$N/err")"; fi
  [ -d "$W/code.git" ] || git init -q --bare "$W/code.git" || die 'the local copy .vid-watch/code.git could not be made'
  # BL2-1 D3.3: views fetches every DevAgent's notes branch and the reports, never main or the export, from the refs its key read
  if [ -n "$VIEWS" ]; then cp "$W/views-refs" "$N/refs"; else G ls-remote "$U" > "$N/refs" 2> "$N/err" || die "the code repository's branches could not be read: $(head -n 1 "$N/err") — the last read is kept"; fi
  awk -v nb="$NB" -v vw="$VIEWS" -v sm="$([ -z "$VIEWS" ] && [ "$SR" = "$REPO" ] && echo 1)" '$2 ~ /^refs\/heads\/vid-results\// || $2 == nb || (vw && $2 ~ /^refs\/heads\/vid-dev\/notes(-[^\/]+)?$/) { print "+" $2 ":" $2 } sm && $2 == "refs/heads/main" { print "+refs/heads/main:refs/watch/spec" }' "$N/refs" > "$N/specs"
  [ ! -s "$N/specs" ] || G fetch -q "$U" $(cat "$N/specs") 2> "$N/err" || die "the code repository's reports could not be fetched: $(head -n 1 "$N/err") — the last read is kept"
  if [ -z "$VIEWS" ] && [ -n "$SR" ] && [ "$SR" != "$REPO" ]; then SU=$(ghw repo view "$SR" --json url --jq .url 2>/dev/null) && [ -n "$SU" ] && G fetch -q "$SU" +refs/heads/main:refs/watch/spec 2>/dev/null || BWHY=${BWHY:-"the spec repository $SR could not be read"}; fi
  G for-each-ref --format='%(refname)' refs/heads/vid-results/ refs/heads/vid-dev/ | awk 'FILENAME == ARGV[1] { R[$2] = 1; next } !($1 in R)' "$N/refs" - | while IFS= read -r r; do G update-ref -d "$r"; done
  # the reports' own files, the notes' records and the export's two files: each read by its path, nothing else
  # LIVE-PANELS §5: a report's branch is parsed once for each commit of it (rsha, each report's); the rows of one that stands are the last read's
  G for-each-ref --format='%(refname)%09%(objectname)%09%(committerdate:unix)' refs/heads/vid-results/ > "$N/rh" || die 'the reports fetched could not be listed — the last read is kept'
  sed 's#^refs/heads/vid-results/##' "$N/rh" | cut -f1,3 > "$N/rtimes"; sed 's#^refs/heads/vid-results/##' "$N/rh" | cut -f1,2 > "$N/rsha"; rm -f "$N/rh"
  : > "$N/new"; if [ -f "$RD/rsha" ] && [ -f "$RD/reports" ]; then awk 'FILENAME == ARGV[1] { O[$0] = 1; next } !($0 in O)' "$RD/rsha" "$N/rsha" | cut -f1 > "$N/ask"; else cut -f1 "$N/rsha" > "$N/ask"; fi
  awk '{ n = split("results.txt grade.txt sorted.txt report.txt staging.txt", f, " "); for (i = 1; i <= n; i++) print $1 "\t" f[i] }' "$N/ask" > "$N/rfs"
  [ ! -s "$N/rfs" ] || { awk -F'\t' '{ print "refs/heads/vid-results/" $1 ":" $1 "/" $2 }' "$N/rfs" | G cat-file --batch | filesin "$N/rfs" > "$N/new"; } || die 'the reports fetched could not be read — the last read is kept'
  keptin "$RD/reports" "$N/rsha" 1 1 > "$N/reports"; rm -f "$N/new" "$N/ask" "$N/rfs"
  : > "$N/notes"; SAVED=''; if G rev-parse -q --verify "$NB" > /dev/null; then SAVED=$(TZ=UTC G log -1 --date=format-local:%Y-%m-%dT%H:%M:%SZ --format=%cd "$NB")
    notesof "$NB" > "$N/notes"; fi
  : > "$N/spec"; : > "$N/dtimes"; EXP=''; if [ -z "$VIEWS" ] && G rev-parse -q --verify refs/watch/spec > /dev/null; then EXP=$(G rev-parse refs/watch/spec)
    for f in DECISIONS.md TEST-DIFFERENCES.md; do R="refs/watch/spec:${SP:+$SP/}$f"; G cat-file -e "$R" 2>/dev/null || continue
      G show "$R" | tr -d '\r' | awk -v f="$f" '{ gsub(/\t/, " "); print f "\t" $0 }' >> "$N/spec"; done;
    # each decision's last change in the export's history, the newest commit whose diff adds its line (a fresh watch folder knows it too)
    TZ=UTC G log --date=format-local:%Y-%m-%dT%H:%M:%SZ --format='%x01%cd' -p refs/watch/spec -- "${SP:+$SP/}DECISIONS.md" | awk '/^\001/ { t = substr($0, 2); next }
      /^[+]- [*][*]D-[0-9]+[*][*] / { id = $0; sub(/^[+]- [*][*]/, "", id); sub(/[*].*/, "", id); if (!(id in S)) { S[id] = 1; print id "\t" t } }' > "$N/dtimes"; fi
  printf 'now\t%s\nrepo\t%s\nlogin\t%s\ndev\t%s\nprefix\t%s\nmode\t%s\ntoken\t%s\nengineer\t%s\nsaved\t%s\nexport\t%s\nboardwhy\t%s\nenvironment\t%s\n' \
    "$NOW" "$REPO" "$LOGIN" "$DEV" "$PFX" "${MODE:-auto}" "$TOK" "$ENG" "$SAVED" "$EXP" "$BWHY" "$ENVW" > "$N/meta"
  # BL2-1 D3.1: views, a read for each DevAgent the registry names (its token, `-` with none, and its engineer, the login it is read as):
  # its notes branch's records and newest commit, and the meta its engineer's refresh would have. `-` is never a registry ViD writes in
  # GitHub auto: planner.sh setup refuses a DevAgent whose name gives no token, and github.sh registry-sync writes each one's token
  if [ -n "$VIEWS" ]; then awk -F'\t' -v O="$ONLY" '{ n = split($8, a, "\036"); for (i = 1; i <= n; i++) if (a[i] ~ /^devagent: /) { m = split(a[i], f, / [|] /); nm = f[1]; sub(/^devagent: */, "", nm); tk = "-"; en = ""
        for (j = 2; j <= m; j++) { if (f[j] ~ /^token: /) tk = substr(f[j], 8); if (f[j] ~ /^engineer: /) en = substr(f[j], 11) } if (nm != "" && !(tk in S) && (O == "" || tk == O)) { S[tk] = 1; print tk "\t" nm "\t" en } } }' "$N/rg" > "$N/das"
    while IFS='	' read -r dt dn de; do D=$N/da/$dt; mkdir -p "$D"; if [ "$dt" = - ]; then NB=refs/heads/vid-dev/notes; DTK=''; else NB=refs/heads/vid-dev/notes-$dt; DTK=$dt; fi; SAVED=''; : > "$D/notes"
      if G rev-parse -q --verify "$NB" > /dev/null; then SAVED=$(TZ=UTC G log -1 --date=format-local:%Y-%m-%dT%H:%M:%SZ --format=%cd "$NB"); notesof "$NB" > "$D/notes"; fi
      printf 'now\t%s\nrepo\t%s\nlogin\t%s\ndev\t%s\nprefix\t%s\nmode\t%s\ntoken\t%s\nengineer\t%s\nsaved\t%s\nexport\t\nboardwhy\t%s\nenvironment\t\n' \
        "$NOW" "$REPO" "$de" "$dn" "$PFX" "${MODE:-auto}" "$DTK" "$de" "$SAVED" "$BWHY" > "$D/meta"; done < "$N/das"; fi
  # BL2-1 D3.3: views swaps the read in itself, once every view is built (vbuild)
  rm -f "$N/refs" "$N/specs" "$N/err" "$N/rg" "$N/bd" "$N/tknums"; [ -n "$VIEWS" ] || { rm -rf "$RD"; mv "$N" "$RD"; rm -rf "${PT:?}"; }; }
# EW-1 the build: one program over the read (and the engineer's readings), in three modes: build writes the cards (rank order,
# a card a line), each card's trace and reach, and the console's file; trace and reach print one argument's chain or counts
bp1() { cat <<'AWK'
function nz(s) { sub(/\+00:00$/, "Z", s); return s }
function mx(a, b) { return (a "" > b "") ? a : b }
function rowsof(s,   o, t) { o = ""; while (match(s, /(ROW|RULE)-[0-9]+/)) { o = addw(o, substr(s, RSTART, RLENGTH)); s = substr(s, RSTART + RLENGTH) } return o }
function fline(b,   a) { split(b, a, "\036"); return a[1] }
function short(c) { return substr(c, 1, 12) }
# dparse <n>: ViD's vid: decision comments on a pull request (or, in GitHub manual, a ticket): its heads, its newest decision, its not yets,
# each row's newest result; and the dev side's asks
function dparse(p,   k, y, s, m, g, j, r) { for (k = 1; k <= CNN[p]; k++) { y = fline(CB[p, k]); if (y ~ /^vid: decision [0-9a-f]+$/) { s = substr(y, 15); HD[p] = addw(HD[p], short(s)); PDS[p] = s; PDB[p] = CB[p, k]; PDT[p] = CC[p, k]
        if (CB[p, k] ~ /\036ticket: not yet/) PNY[p]++; m = split(CB[p, k], g, "\036"); for (j = 3; j <= m; j++) if (match(g[j], /^(ROW|RULE)-[0-9]+ /)) { r = substr(g[j], 1, RLENGTH - 1); if (CC[p, k] >= RST_T[r]) { RST[r] = substr(g[j], RLENGTH + 1); RST_T[r] = CC[p, k]; RST_P[r] = p; RST_H[r] = short(s) } } }
      if (y ~ /^vid: decide /) { PASK[p] = CC[p, k] } } }
# DR-4: an engineer's decision as DevAgent writes it, `<what> | why: <reason> — decided by <login>`: byof its login, nodec the why without it
function byof(s) { if (!match(s, /decided by [A-Za-z0-9-]+/)) return ""; return substr(s, RSTART + 11, RLENGTH - 11) }
function nodec(s) { sub(/ *— *decided by [A-Za-z0-9-]+ *$/, "", s); return s }
# newer <report> <report>: by the report's own time (its branch's commit in .vid-watch/code.git, in seconds), then its attempt, never its name
function newer(a, b,   ka, kb) { if (RTM[a] + 0 != RTM[b] + 0) return RTM[a] + 0 > RTM[b] + 0; ka = a; sub(/.*-/, "", ka); kb = b; sub(/.*-/, "", kb); return ka + 0 > kb + 0 }
function nwords(l,   a) { return (l == "") ? 0 : split(l, a, " ") }
function deps(mods,   a, n, i, o, d, b, m, j) { o = ""; n = split(mods, a, " "); for (i = 1; i <= n; i++) { d = DEP[a[i]]; m = split(d, b, " "); for (j = 1; j <= m; j++) if (!hasw(mods, b[j])) o = addw(o, b[j]) } return o }
function wideall(mods,   a, n, i) { n = split(mods, a, " "); for (i = 1; i <= n; i++) if (hasw(DEP[a[i]], "all")) return 1; return 0 }
# a step's dependents, every step that builds on it at any depth (the board's step lines and the tickets' own)
function dependents(s,   o, q, i, x, k, a, n, j, ch) { o = ""; q = s; ch = 1
  while (ch) { ch = 0; for (x in BO) { if (hasw(o, x) || x == s) continue; n = split(BO[x], a, " "); for (j = 1; j <= n; j++) if (a[j] == s || hasw(o, a[j])) { o = addw(o, x); ch = 1; break } } }
  return o }
function stepof(c) { return (CT[c] != "") ? TSTEP[CT[c]] : CSTEP[c] }
function merged(s,   t) { t = STEPT[s]; return (t != "" && TPR[t] != "" && PST[TPR[t]] == "MERGED") }
function tkwords(t) { return "#" t " " TSTEP[t] ", stage " (TSTAGE[t] == "" ? "?" : TSTAGE[t]) ", modules " (TMOD[t] == "" ? "none" : TMOD[t]) ", rows " (TROWS[t] == "" ? "none" : TROWS[t]) }
function whenof(t, p,   o) { o = ""; if (t != "") o = "stage " (TSTAGE[t] == "" ? "?" : TSTAGE[t]) ", step " TSTEP[t] ", ticket #" t; if (p != "") o = o (o == "" ? "" : ", ") "pull request #" p; return (o == "" ? "not found" : o) }
function undoof(s,   i) { i = match(s, /(undo: |roll(ed)? back|rollback)/); return i ? substr(s, i) : "not found" }
function newcard(id, fam) { NC++; CI[NC] = id; IDX[id] = NC; CF[NC] = fam; CMOV[NC] = "none"; return NC }
function setw(c, what, who, why, t, p, rows, mods, tm) { CW[c] = what; CWHO[c] = who; CWHY[c] = (why == "" ? "not found" : why); CT[c] = t; CP[c] = p; CR[c] = rows; CM[c] = mods; CTM[c] = nz(tm) }
function role(p, what,   i, o, a, n, j, x, w) { o = ""; for (i = 1; i <= PCN[p]; i++) { n = split(PCM[p, i], a, "\036"); for (j = 1; j <= n; j++) { x = a[j]; if (x !~ /^Decisions: /) continue; x = substr(x, 12); w = x; sub(/ [|] why:.*/, "", w)
      if (tr(w) == what) { ROLEC = PCO[p, i]; ROLER = PRL[p, i]; o = "Role: " PRL[p, i] ", commit " short(PCO[p, i]) } } } return o }
function trow(r,   t) { for (t in TROWS) if (hasw(TROWS[t], r)) return t; return "" }
BEGIN { FS = "\t" }
{ f = FILENAME; sub(/.*\//, "", f) }
f == "meta" { M[$1] = $2; next }
f == "subs" { SUBP[$1] = $2; next }
f == "rtimes" { RTM[$1] = $2; next }
f == "dtimes" { DTM[$1] = $2; next }
f == "issues" { s = $1; n = $2; B = $9; if (s == "ticket") { TK[n] = 1; TKS[n] = $3; TKL[n] = $5; TKB[n] = B; TKU[n] = $7 } else if (s == "watch") { WI[n] = 1; WIA[n] = $4; WIB[n] = B; WIS[n] = $3 } else if (s == "registry") REGB = B; else if (s == "board") { BOB = B; BON = n } next }
f == "comments" { n = $1; k = $2 + 0; CA[n, k] = $3; CC[n, k] = nz($4); CU[n, k] = $5; CB[n, k] = $6; if (k > CNN[n]) CNN[n] = k; next }
f == "prs" { if ($1 == "pr") { p = $2; PS[p] = 1; PST[p] = $3; PH[p] = $4; PMG[p] = $5; PUP[p] = nz($6); PCL[p] = $7; PB[p] = $8 } else { p = $2; PCN[p]++; i = PCN[p]; PCO[p, i] = $3; PCD[p, i] = nz($4); PCM[p, i] = $5
    PRL[p, i] = ""; n = split($5, a, "\036"); for (j = 1; j <= n; j++) if (a[j] ~ /^Role: /) PRL[p, i] = tr(substr(a[j], 7)); if (nz($4) > PLAST[p]) PLAST[p] = nz($4) } next }
f == "reports" { RL[$1, ++RLN[$1, $2]] = $3; RF[$1, $2] = 1; RID[$1] = 1; next }
f == "notes" { x = $2; gsub(/\037/, "\t", x); NTL[$1, ++NTN[$1]] = x; NTF[$1] = 1; next }
f == "spec" { SPL[$1, ++SPN[$1]] = $2; next }
f == "readings" { if ($1 == "flag") { RDF[$2] = RDF[$2] " " $3; RDW[$2, $3] = $4 } else if ($1 == "size") RDS[$2] = $3; else if ($1 == "un") { UNN++; UNP[UNN] = $2; UNW[UNN] = $3; UNL[UNN] = $4 } next }
f == "sigs" { SG[$1] = $2; SGT[$1] = $3; next }
f == "form" { if ($1 == "id") FMID = $2; else if ($1 == "field") { FMF[$2] = $3 } else if ($1 == "mark") { FMK[$2] = $3; FMW[$2] = $4; FMKN++; FMKO[FMKN] = $2 } else if ($1 == "state") FMS = $2; next }
AWK
}
bp2() { cat <<'AWK'
END { NOW = M["now"]; LOGIN = M["login"]; DEV = M["dev"]; PFX = M["prefix"]; MODE = M["mode"]; MYTOK = M["token"]; MYENG = M["engineer"]
  # the registry: each DevAgent's token and engineer
  n = split(REGB, a, "\036"); for (i = 1; i <= n; i++) if (a[i] ~ /^devagent: /) { m = split(a[i], g, / [|] /); nm = g[1]; sub(/^devagent: */, "", nm)
      for (j = 2; j <= m; j++) { if (g[j] ~ /^token: /) DTOK[nm] = substr(g[j], 8); if (g[j] ~ /^engineer: /) DENG[nm] = substr(g[j], 11) } }
  # the board (EW-4.7): its lines, line for line, by the one parse (lib/board.awk, BL-B5)
  bdparse(BOB)
  if (MODE == "") MODE = "auto"; MYMODS = WMD[LOGIN]; HL = PFX "dev-" MYTOK
  # the tickets: the body and its parts, the step line, the module table, the answers, the decisions quoted
  for (t in TK) { b = TKB[t]; for (k = 1; k <= CNN[t]; k++) if (index(fline(CB[t, k]), "Ticket #" t ", part") == 1) b = b "\036" CB[t, k]
    n = split(b, a, "\036"); sec = ""; dc = 0; mc = 0
    for (i = 1; i <= n; i++) { x = a[i]
      if (x ~ /^## /) { sec = substr(x, 4); continue } if (x == "The answers they cite:") { sec = "answers"; continue }
      if (x ~ /^- step: /) TSTEP[t] = tr(substr(x, 9)); if (x ~ /^- stage: /) { y = tr(substr(x, 10)); sub(/[, ].*/, "", y); TSTAGE[t] = y } if (x ~ /^- kind: /) TKIND[t] = tr(substr(x, 9)); if (x ~ /^- rows: /) TROWS[t] = tr(substr(x, 9))
      if (x ~ /^> step /) { m = split(substr(x, 3), g, / [|] /); for (j = 2; j <= m; j++) { if (g[j] ~ /^modules:/) { y = tr(substr(g[j], 9)); gsub(/,/, " ", y); TMOD[t] = y } if (g[j] ~ /^builds-on:/) { y = tr(substr(g[j], 11)); gsub(/,/, " ", y); TBO[t] = (y == "-" ? "" : y) } } }
      if (x ~ /^> *[|]/) { m = split(x, g, "|"); if (!mc) { for (j = 2; j < m; j++) { y = tr(g[j]); if (y == "Module") mc = j; if (y == "Dependents") dc = j } continue }
        if (x ~ /^> *[|][ \t:|-]*$/) continue; y = tr(g[mc]); gsub(/`/, "", y); z = tr(g[dc]); gsub(/[,`]/, " ", z); z = tr(z); if (z == "-") z = ""; if (y != "") { gsub(/ +/, " ", z); DEP[y] = z } continue }
      if (sec == "answers" && x ~ /^> /) { ANN[t]++; ANS[t, ANN[t]] = substr(x, 3) }
      if (sec == "Decisions" && match(x, /\*\*D-[0-9]+\*\*/)) { d = substr(x, RSTART + 2, RLENGTH - 4); if (!(d in TQD) || t + 0 < TQD[d] + 0) TQD[d] = t }
      if (sec == "Requirements") { y = x; while (match(y, /REQ-[0-9]+/)) { TREQ[t] = addw(TREQ[t], substr(y, RSTART, RLENGTH)); y = substr(y, RSTART + RLENGTH) } } }
    if (TSTEP[t] != "") { STEPT[TSTEP[t]] = t; if (!(TSTEP[t] in BO)) BO[TSTEP[t]] = TBO[t]; if (STMOD[TSTEP[t]] == "") STMOD[TSTEP[t]] = TMOD[t] }
    m = split(TKL[t], g, ","); for (j = 1; j <= m; j++) if (index(g[j], PFX "dev-") == 1) THOLD[t] = substr(g[j], length(PFX) + 5) }
  # the pull requests: the ticket, the Decisions section, the heads, ViD's decisions, the engineers' EN: decisions and the replies
  for (p in PS) { split(PB[p], a, "\036"); x = a[1]; sub(/^ticket: #/, "", x); sub(/[^0-9].*/, "", x); if (x == "" && MODE == "manual") { m = split(PCL[p], g, ","); for (j = 1; j <= m; j++) if (g[j] in TK) { x = g[j]; break } else if (g[j] in SUBP) { x = SUBP[g[j]]; break } }
    PT[p] = x; if (x != "" && (TPR[x] == "" || PST[TPR[x]] != "OPEN")) TPR[x] = p
    n = split(PB[p], a, "\036"); on = 0; PDN[p] = 0; for (i = 1; i <= n; i++) { y = a[i]; if (!on) { if (y ~ /^Decisions: none/) { PSEC[p] = 1; break } if (y == "Decisions:") { on = 1; PSEC[p] = 1 } continue }
      if (y ~ /^- /) { PDN[p]++; PDL[p, PDN[p]] = substr(y, 3); continue } if (tr(y) == "") continue; break }
    HD[p] = ""; if (PH[p] != "") HD[p] = addw(HD[p], short(PH[p])); PNY[p] = 0; PDS[p] = ""
    dparse(p) }
  # in GitHub manual ViD decides a ticket, its vid: decision a comment on the ticket (§11): read as a pull request's are
  for (p in PS) AU[p] = 1; if (MODE == "manual") for (t in TK) { dparse(t); if (PDS[t] != "" && !(t in PS)) { AU[t] = 1; PT[t] = t } }
  # the reports, newest attempt of each: head reports' stand-ins, grades, sorts, red runs, deploys' staging
  for (id in RID) { k = id; sub(/.*-/, "", k); base = id; sub(/-[0-9]+$/, "", base); if (k + 0 > NEWK[base] + 0) { NEWK[base] = k + 0; NEWI[base] = id } }
  for (base in NEWI) { id = NEWI[base]
    if (id ~ /^pr-[0-9]+-/) { p = id; sub(/^pr-/, "", p); sub(/-.*/, "", p); h = id; sub(/^pr-[0-9]+-/, "", h); sub(/-[0-9]+$/, "", h); HD[p] = addw(HD[p], h); HRN[p]++; HRI[p] = addw(HRI[p], id)
      for (i = 1; i <= RLN[id, "results.txt"]; i++) { y = RL[id, i]; if (y ~ /^commit: /) RCOM[id] = substr(y, 9); if (y ~ /^stand-in: /) { SIN[p]++; SIT[p, SIN[p]] = substr(y, 11); SIR[p, SIN[p]] = id } } }
    else if (id ~ /^grade-pr-[0-9]+-/) { p = id; sub(/^grade-pr-/, "", p); sub(/-.*/, "", p); if (GRADE[p] == "" || newer(id, GRADE[p])) GRADE[p] = id }
    else if (id ~ /^sort-pr-[0-9]+-/) { p = id; sub(/^sort-pr-/, "", p); sub(/-.*/, "", p); if (SORT[p] == "" || newer(id, SORT[p])) SORT[p] = id }
    else if (id ~ /^red-[0-9]+-/) { t = id; sub(/^red-/, "", t); sub(/-.*/, "", t); RED[t] = id }
    else if (id ~ /^deploy-[0-9]+-/) { o = id; sub(/^deploy-/, "", o); sub(/-.*/, "", o); DPL[o] = id } }
  for (p in GRADE) { id = GRADE[p]; for (i = 1; i <= RLN[id, "grade.txt"]; i++) { y = RL[id, i]; if (y ~ /^commit: /) GCOM[p] = substr(y, 9)
      if (y ~ /^finding: /) { GFN[p]++; GF[p, GFN[p]] = y; m = split(y, g, " — "); w = (m >= 2) ? tr(g[2]) : tr(substr(y, 10)); GFW[p, GFN[p]] = w; if (PT[p] != "") { if (!index(FWT[w], " " PT[p] " ")) { FWT[w] = FWT[w] " " PT[p] " "; FWC[w]++ } } }
      else if (match(y, /^(ROW|RULE)-[0-9]+ (breached|unclear)/)) { r = y; sub(/ .*/, "", r); GBRW[r] = (GBRW[r] == "" ? "" : GBRW[r] "; ") y " (" id ")" } } }
  # rows on a stand-in: the rows of a ticket whose pull request's head reports name one, and staging's stand-in seams; less those proven real
  for (p in SIN) if (PT[p] != "") { m = split(TROWS[PT[p]], g, " "); for (j = 1; j <= m; j++) SR[g[j]] = 1 }
  for (o in DPL) { id = DPL[o]; for (i = 1; i <= RLN[id, "staging.txt"]; i++) { y = RL[id, i]
      if (match(y, /^seam: (ROW|RULE)-[0-9]+ stand-in/)) { r = y; sub(/^seam: /, "", r); sub(/ .*/, "", r); w = y; sub(/^[^—]*— */, "", w); SEN[o]++; SER[o, SEN[o]] = r; SEW[o, SEN[o]] = (w == y ? "" : w); SR[r] = 1 }
      if (match(y, /^seam: (ROW|RULE)-[0-9]+ real/)) { r = y; sub(/^seam: /, "", r); sub(/ .*/, "", r); SREAL[r] = 1 }
      if (y ~ /^differs: / && y != "differs: none") SDIF[o] = (SDIF[o] == "" ? "" : SDIF[o] "; ") substr(y, 10) } }
  for (r in SREAL) delete SR[r]
  # rows struggled: a pull request with three heads or more or a not yet; a fix ticket's rows
  for (p in PS) if (PT[p] != "" && (nwords(HD[p]) >= 3 || PNY[p] > 0)) { m = split(TROWS[PT[p]], g, " "); for (j = 1; j <= m; j++) STRG[g[j]] = 1 }
  for (t in TK) if (TKIND[t] == "fix") { m = split(TROWS[t], g, " "); for (j = 1; j <= m; j++) { STRG[g[j]] = 1; FIXT[g[j]] = addw(FIXT[g[j]], "#" t) } }
  # the watch issues: the logs' checks (by their owner), the probes, the findings
  NCK = 0; for (w in WI) { x = fline(WIB[w]); lg = ""; if (x ~ /^vid: watch log /) { lg = x; sub(/^vid: watch log /, "", lg); sub(/ stage .*/, "", lg); st = x; sub(/.* stage /, "", st); if (lg == WIA[w]) LOGOF[lg, st] = w; else lg = "" }
    if (x == "vid: watch finding") { m = split(WIB[w], g, "\036"); kd = ""; ab = ""; for (j = 2; j <= m; j++) { if (g[j] ~ /^kind: /) kd = tr(substr(g[j], 7)); if (g[j] ~ /^about: /) ab = substr(g[j], 8) }
      q = split(ab, hh, /, */); for (j = 1; j <= q; j++) { y = tr(hh[j]); if (y != "") FND[y] = (FND[y] == "" ? "" : FND[y] "; ") "finding #" w " (" kd ")" } }
    for (k = 1; k <= CNN[w]; k++) { y = fline(CB[w, k])
      if (y ~ /^vid: probe .* attempt [0-9]+$/) { id = y; sub(/^vid: probe /, "", id); sub(/ attempt [0-9]+$/, "", id); at = y; sub(/.* attempt /, "", at); m = split(CB[w, k], g, "\036"); ob = ""
        for (j = m; j >= 1; j--) if (g[j] ~ /^observed: /) { ob = g[j]; break } ow = ob; sub(/^observed: [^ ]* /, "", ow); sub(/ .*/, "", ow)
        PBN[id]++; PBL[id, PBN[id]] = CU[w, k]; PBK[id, PBN[id]] = at; PBO[id, PBN[id]] = ow; PBW[id, PBN[id]] = (x ~ /^vid: watch log / ? WIA[w] "'s log" : "watch #" w); PBT[id, PBN[id]] = CC[w, k]
        if (at + 0 > PBMAX[id] + 0) PBMAX[id] = at + 0; continue }
      if (lg == "" || CA[w, k] != lg) continue; m = split(CB[w, k], g, "\036")
      for (j = 1; j <= m; j++) { y = g[j]; if (y !~ /^checked: /) continue; y = substr(y, 10); vd = ""; nr = ""
        if (match(y, / fine — /)) vd = "fine"; else if (match(y, / doubt — /)) vd = "doubt"; else if (match(y, / raised #[0-9]+ — /)) vd = "raised"; if (vd == "") continue
        id = substr(y, 1, RSTART - 1); ln = substr(y, RSTART + RLENGTH); if (vd == "raised") { nr = substr(y, RSTART + 8); sub(/ .*/, "", nr) }
        NCK++; KI[NCK] = id; KV[NCK] = vd; KL[NCK] = lg; KT[NCK] = CC[w, k]; KW[NCK] = ln; KR[NCK] = nr; if (lg == LOGIN && CC[w, k] > MYLAST) MYLAST = CC[w, k] } } }
AWK
}
bp3() { cat <<'AWK'
  # the cards, five families, each field from its own source
  NC = 0
  # P and B: DECISIONS.md at the export (a dev-side line is the dev side's, B)
  for (i = 1; i <= SPN["DECISIONS.md"]; i++) { x = SPL["DECISIONS.md", i]; if (!match(x, /^- \*\*D-[0-9]+\*\* /)) continue; id = substr(x, 5, RLENGTH - 7); rest = substr(x, RLENGTH + 1)
    rule = rest; sub(/ [|] why: .*/, "", rule); why = ""; if (match(rest, / [|] why: /)) { why = substr(rest, RSTART + RLENGTH); sub(/ [|] .*/, "", why) }
    rb = ""; if (match(rule, / [|] replaced-by: .*/)) { rb = substr(rule, RSTART + 16); rule = substr(rule, 1, RSTART - 1) }
    ds = (rest ~ /[|] origin: dev-side/); pr0 = (rest ~ /[|] origin: proposal/); ap = ""; if (match(rest, /[|] applies-to: [^|]*/)) { ap = substr(rest, RSTART + 13, RLENGTH - 13); gsub(/,/, " ", ap); ap = tr(ap); gsub(/ +/, " ", ap) }
    en = ""; if (match(rest, /[|] enforced: [^|]*/)) en = tr(substr(rest, RSTART + 11, RLENGTH - 11))
    c = newcard(id, ds ? "B" : "P"); rows = ""; mods = ""; m = split(ap, g, " "); for (j = 1; j <= m; j++) { if (g[j] ~ /^(ROW|RULE)-[0-9]+$/) rows = addw(rows, g[j]); else if (g[j] !~ /^(REQ|DIF|A)-[0-9]+$/ && g[j] !~ /^[A-Z]+-[0-9]+$/) { y = g[j]; gsub(/\./, "/", y); mods = addw(mods, y) } }
    CSP[c] = (rest ~ /[|] scope: project/); t = ""; p = ""; who = "the spec (DECISIONS.md)"; if (pr0) who = "a default ViD chose (origin: proposal)"
    if (ds) { if (en ~ /^ticket [0-9]+$/) { t = substr(en, 8); p = TPR[t] } ROLEC = ""; r0 = (p != "") ? role(p, tr(rule)) : ""; who = "the dev side" (t != "" ? ", ticket #" t : "") (r0 != "" ? ", " r0 : ""); CCOM[c] = ROLEC; if (en ~ /^deploy /) CWHEN[c] = "deploy report " substr(en, 8) }
    if (match(rule " " why, /decided by [A-Za-z0-9-]+/)) who = byof(rule " " why) " (decided by), the dev side"; why = nodec(why)
    setw(c, tr(rule), who, why, t, p, rows, mods, DTM[id]); CWHY[c] = (why == "" ? "not given" : why); CPROP[c] = pr0; CDS[c] = ds; CEN[c] = en; CXR[c] = rows
    if (rb != "") CMOV[c] = "replaced by " rb
    if (t == "" && (id in TQD)) { CSTEP[c] = TSTEP[TQD[id]]; CWHEN[c] = "quoted by ticket #" TQD[id] " (stage " TSTAGE[TQD[id]] ", step " TSTEP[TQD[id]] ")"; CQT[c] = TQD[id] }
    CTXT[c] = rest }
  # B: each open pull request's Decisions lines (in GitHub manual also a merged unit's while its ticket is open), its section first, then
  # each line its commits carried that the section dropped (with no section at all, the commits' lines are its lines)
  for (p in PS) { if (PT[p] == "" || !(PST[p] == "OPEN" || (MODE == "manual" && PST[p] == "MERGED" && TKS[PT[p]] == "open"))) continue; t = PT[p]; delete SEEN
    for (k = 1; k <= PDN[p]; k++) { x = PDL[p, k]; w = x; sub(/ [|] why:.*/, "", w); sub(/ [|] scope: project$/, "", w); w = tr(w); SEEN[w] = 1
      c = newcard("pr#" p "." k, "B"); why = ""; if (match(x, / [|] why: /)) { why = substr(x, RSTART + RLENGTH); sub(/ [|] .*/, "", why) }
      ROLEC = ""; r0 = role(p, w); who = (r0 != "") ? r0 : "the dev side (#" p "'s description)"; if (match(x, /decided by [A-Za-z0-9-]+/)) who = byof(x) " (decided by), the dev side"; why = nodec(why)
      CSP[c] = (x ~ /[|] scope: project$/); setw(c, w, who, why, t, p, CSP[c] ? rowsof(x) : TROWS[t], TMOD[t], PLAST[p]); if (why == "") CWHY[c] = "not given"; CCOM[c] = (ROLEC != "" ? ROLEC : PH[p]); CXR[c] = rowsof(x); CTXT[c] = x
      for (i = 1; i <= PCN[p]; i++) { m = split(PCM[p, i], g, "\036"); for (j = 1; j <= m; j++) if (g[j] ~ /^Decisions: / && g[j] != "Decisions: none") { y = substr(g[j], 12); z = y; sub(/ [|] why:.*/, "", z); if (tr(z) == w && y != x) CMOV[c] = "rewritten between commits: " y " (in " short(PCO[p, i]) ")" } } }
    kk = PDN[p]; for (i = 1; i <= PCN[p]; i++) { m = split(PCM[p, i], g, "\036"); for (j = 1; j <= m; j++) { if (g[j] !~ /^Decisions: / || g[j] == "Decisions: none") continue; y = substr(g[j], 12); z = y; sub(/ [|] why:.*/, "", z); z = tr(z); if (z in SEEN) continue; SEEN[z] = 1
        kk++; c = newcard("pr#" p "." kk, "B"); why = ""; if (match(y, / [|] why: /)) { why = substr(y, RSTART + RLENGTH); sub(/ [|] .*/, "", why) }
        setw(c, z, "Role: " PRL[p, i] ", commit " short(PCO[p, i]), why, t, p, TROWS[t], TMOD[t], PLAST[p]); if (why == "") CWHY[c] = "not given"; CCOM[c] = PCO[p, i]; if (PSEC[p]) CMOV[c] = "dropped: in commit " short(PCO[p, i]) ", not in the description"; CTXT[c] = y } } }
  # P: each Question: comment on a ticket or its pull request, keyed <n>:<k> as ViD's queue keys it, with any RM: answer
  for (n in CNN) { if (!(n in TK) && !(n in PS)) continue; t = (n in TK) ? n : PT[n]
    for (k = 1; k <= CNN[n]; k++) { y = fline(CB[n, k]); if (!isq(y)) continue
      an = ""; at = ""; for (j = 1; j <= CNN[n]; j++) { if (fline(CB[n, j]) == "RM: " y) { an = CB[n, j]; at = CC[n, j] } else if (j > k && fline(CB[n, j]) == "DM: withdrawn \"" y "\"") { an = "\036taken back by DevAgent"; at = CC[n, j] } }
      c = newcard("q#" n ":" k, "P"); m = split(CB[n, k], g, "\036"); rl = ""; df = ""; for (j = 1; j <= m; j++) { if (rl == "" && match(g[j], /(^|[^A-Z])(TA|BU|FX|TM|AN|DM|GR|SR|DP)([^A-Z]|$)/)) { rl = substr(g[j], RSTART, RLENGTH); gsub(/[^A-Z]/, "", rl) } if (df == "" && match(g[j], /[Dd]efault: /)) df = substr(g[j], RSTART + RLENGTH) }
      r = rowsof(y); setw(c, y, CA[n, k] (rl != "" ? " (" rl ")" : ""), df, t, (n in PS) ? n : TPR[t], (r != "" ? r : TROWS[t]), TMOD[t], mx(CC[n, k], at))
      CQA[c] = (an != ""); if (an != "") { split(an, g, "\036"); CANS[c] = g[2] } } }
  # T: the stand-ins at each head, a card a row of its ticket; staging's stand-in seams
  for (p in SIN) { t = PT[p]; if (t == "") continue; w = ""; why = ""; for (i = 1; i <= SIN[p]; i++) { m = split(SIT[p, i], g, " — "); w = w (w == "" ? "" : "; ") tr(g[1]) (m >= 3 ? " (tests: " tr(g[2]) "; production: " tr(g[3]) ")" : "")
      for (j = 1; j <= SPN["TEST-DIFFERENCES.md"]; j++) if (index(SPL["TEST-DIFFERENCES.md", j], tr(g[1]))) why = (why == "" ? "" : why "; ") SPL["TEST-DIFFERENCES.md", j] }
    m = split(TROWS[t], g, " "); for (j = 1; j <= m; j++) { c = newcard("si " g[j] "@#" p, "T"); setw(c, g[j] " held against a stand-in at #" p ": " w, "TM (head report " SIR[p, 1] ")", why, t, p, g[j], TMOD[t], PLAST[p]); CCOM[c] = RCOM[SIR[p, 1]]; CSI[c] = 1 } }
  for (o in SEN) for (i = 1; i <= SEN[o]; i++) { r = SER[o, i]; t = trow(r); c = newcard("si " r "@#" o, "T")
    setw(c, r " on staging against a stand-in: " SEW[o, i] (SDIF[o] != "" ? "; staging differs: " SDIF[o] : ""), "DP (staging report " DPL[o] ")", SEW[o, i], "", "", r, (t != "" ? TMOD[t] : ""), ""); CSTEP[c] = (t != "" ? TSTEP[t] : ""); CSI[c] = 1; CREAL[c] = 1; CWHEN[c] = "staging okay #" o (t != "" ? ", rows of ticket #" t : "") }
  # A: each head's decision, the rows accepted short, the newest grade's findings
  for (p in AU) { t = PT[p]; if (t == "") continue; pp = (p in PS) ? p : ""
    if (PDS[p] != "") { c = newcard("ac#" p, "A"); m = split(PDB[p], g, "\036"); w = ""; for (j = 3; j <= m; j++) if (g[j] != "") w = w (w == "" ? "" : "; ") g[j]
      y = g[2]; sub(/^ticket: /, "", y); setw(c, "#" p " at " short(PDS[p]) ": " y, "ViD (vid: decision at " short(PDS[p]) ")", w, t, pp, TROWS[t], TMOD[t], mx(PLAST[p], PDT[p])); CCOM[c] = PDS[p]
      for (j = 3; j <= m; j++) if (match(g[j], /^(ROW|RULE)-[0-9]+ (known limit|accepted by ruling)/)) { r = g[j]; sub(/ .*/, "", r); c = newcard("ac#" p " " r, "A"); s0 = substr(g[j], length(r) + 2)
          setw(c, r " " s0 " at #" p, "ViD (vid: decision at " short(PDS[p]) ")", "", t, pp, r, TMOD[t], mx(PLAST[p], PDT[p])); CCOM[c] = PDS[p]; CSHORT[c] = 1; if (s0 ~ /^known limit/) CREAL[c] = 1 } }
    if (SORT[p] != "") { id = SORT[p]; for (i = 1; i <= RLN[id, "sorted.txt"]; i++) { y = RL[id, i]; if (!match(y, /^(ROW|RULE)-[0-9]+ (prove it real|note it) — /)) continue; r = y; sub(/ .*/, "", r); s0 = (y ~ /prove it real/) ? "prove it real" : "note it"
        rs = substr(y, RLENGTH + 1); sub(/ — .*/, "", rs); cid = "ac#" p " " r; c = (cid in IDX) ? IDX[cid] : newcard(cid, "A")
        if (CW[c] == "") setw(c, r " " s0 " at #" p, "SR (sort report " id ")", rs, t, p, r, TMOD[t], mx(PLAST[p], PDT[p])); else { CW[c] = CW[c] "; " s0 " (sort report " id ")"; CWHY[c] = (CWHY[c] == "not found" ? rs : CWHY[c] "; " rs) }
        CSHORT[c] = 1; if (s0 == "prove it real") CREAL[c] = 1 } }
    for (k = 1; k <= GFN[p]; k++) { c = newcard("ac#" p "." k, "A"); y = GF[p, k]; m = split(y, g, " — "); why = ""; for (j = 3; j <= m; j++) why = why (why == "" ? "" : " — ") g[j]
      setw(c, GFW[p, k], "GR (grade " GRADE[p] ")", why, t, p, rowsof(y), TMOD[t], mx(PLAST[p], PDT[p])); CCOM[c] = GCOM[p]; CRPT[c] = (FWC[GFW[p, k]] >= 2); CTXT[c] = y } }
  # O: the owner's rulings on the board, and the answers the tickets quote
  for (i = 1; i <= NBQ; i++) { c = newcard("own " BQ[i], "O"); setw(c, BQA[i], (BQR[i] == "waiting" ? "waiting on the owner" : "the owner (the board, in ViD's words)"), BQR[i], "", "", "", "", "") }
  for (t in ANN) for (i = 1; i <= ANN[t]; i++) { x = ANS[t, i]; if (!match(x, /^A-[0-9]+/)) continue; id = "own " substr(x, 1, RLENGTH); w = substr(x, RLENGTH + 1); sub(/^ *[|] */, "", w)
    if (id in IDX) { c = IDX[id]; CWHEN[c] = CWHEN[c] ", #" t; continue } c = newcard(id, "O"); setw(c, w, "the owner (an answer)", "", "", "", "", "", ""); CWHEN[c] = "quoted by ticket #" t; CSTEP[c] = TSTEP[t] }
  # B: an unrecorded decision the engineer's agent named (EW-1.4, flag 11)
  for (i = 1; i <= UNN; i++) { p = UNP[i]; UK[p]++; c = newcard("un#" p "." UK[p], "B"); t = PT[p]; setw(c, UNW[i], "the dev side, unrecorded (read by " UNL[i] "'s agent)", "", t, p, TROWS[t], TMOD[t], PLAST[p]); CUN[c] = 1 }
AWK
}
bp4() { cat <<'AWK'
  # each card's fields from its sources; overlaps by the rows decisions name themselves
  for (c = 1; c <= NC; c++) if ((CF[c] == "P" || CF[c] == "B") && CXR[c] != "") { m = split(CXR[c], g, " "); for (j = 1; j <= m; j++) OVR[g[j]] = OVR[g[j]] " " c }
  FW[1] = "stands on a stand-in"; FW[2] = "accepted short"; FW[3] = "defaulted"; FW[4] = "repeats"; FW[5] = "wide and unheld"; FW[6] = "no reason"; FW[7] = "moved"; FW[8] = "struggled"; FW[9] = "too small"; FW[10] = "costly to undo, missing its part"; FW[11] = "unrecorded"
  for (c = 1; c <= NC; c++) { id = CI[c]; rows = CR[c]; mods = CM[c]; t = CT[c]; p = CP[c]
    if (CWHEN[c] == "") CWHEN[c] = whenof(t, p)
    dp = deps(mods); CDP[c] = nwords(dp); b = ""; if (rows != "") b = "rows " rows; if (CSP[c]) b = b (b == "" ? "" : "; ") "scope: project"; if (mods != "") b = b (b == "" ? "" : "; ") "modules " mods (dp != "" ? "; depending: " dp : "")
    CBND[c] = (b == "" ? "not found" : b)
    h = ""; m = split(rows, g, " "); for (j = 1; j <= m; j++) { r = g[j]; h = h (h == "" ? "" : "; ") r " " (r in RST ? RST[r] " (#" RST_P[r] " at " RST_H[r] ")" : "no result yet") (r in SR ? ", only against a stand-in" : "") }
    CHLD[c] = (h == "" ? "not found" : h)
    CUND[c] = undoof(CW[c] " " CWHY[c] " " CTXT[c])
    o = ""; m = split(CXR[c], g, " "); for (j = 1; j <= m; j++) { q = split(OVR[g[j]], u, " "); for (i = 1; i <= q; i++) if (u[i] != c && !hasw(o, CI[u[i]])) o = o (o == "" ? "" : "; ") CI[u[i]] " (" g[j] ")" }
    COVL[c] = (o == "" ? "none" : o)
    sp = p; if (sp == "" && rows != "") { split(rows, g, " "); sp = TPR[trow(g[1])] } s = ""
    if (sp != "") s = "heads " nwords(HD[sp]) ", not yet " PNY[sp] " (#" sp ")"; m = split(rows, g, " "); fx = ""; gb = ""; for (j = 1; j <= m; j++) { if (FIXT[g[j]] != "") fx = addw(fx, FIXT[g[j]]); if (GBRW[g[j]] != "") gb = gb (gb == "" ? "" : "; ") GBRW[g[j]] }
    if (fx != "") s = s (s == "" ? "" : "; ") "fix tickets " fx; if (gb != "") s = s (s == "" ? "" : "; ") "grader: " gb; CSTR[c] = (s != "" ? s : (sp == "" && rows == "" ? "not found" : "none"))
    k0 = ""; for (i = 1; i <= NCK; i++) if (KI[i] == id) k0 = k0 (k0 == "" ? "" : "; ") KL[i] " " KV[i] (KR[i] != "" ? " #" KR[i] : "") " " substr(KT[i], 1, 10) ": " KW[i]
    for (i = 1; i <= PBN[id]; i++) k0 = k0 (k0 == "" ? "" : "; ") "probe attempt " PBK[id, i] " " PBO[id, i] " on " PBW[id, i]; if (FND[id] != "") k0 = k0 (k0 == "" ? "" : "; ") FND[id]
    CCHK[c] = (k0 == "" ? "none" : k0)
    # flags, facts never a score (EW-1)
    fl = ""; ff = 0; m = split(rows, g, " "); for (j = 1; j <= m; j++) if (g[j] in SR) ff = 1; if (ff || CSI[c]) fl = fl " 1"
    if (CSHORT[c]) fl = fl " 2"; if ((CF[c] == "P" && substr(id, 1, 2) == "q#" && !CQA[c]) || CPROP[c]) fl = fl " 3"; if (CRPT[c]) fl = fl " 4"
    if ((CF[c] == "P" || CF[c] == "B") && (CSP[c] || wideall(mods)) && rows == "") fl = fl " 5"; if ((CF[c] == "P" || CF[c] == "B") && CWHY[c] == "not given") fl = fl " 6"
    if ((CF[c] == "P" || CF[c] == "B") && (CMOV[c] != "none" || COVL[c] != "none")) fl = fl " 7"; ff = 0; for (j = 1; j <= m; j++) if (g[j] in STRG) ff = 1; if (ff) fl = fl " 8"
    ag = RDF[id]; if (CUN[c]) ag = ag " 11"; CFL[c] = tr(fl); CAG[c] = tr(ag); fs = 99; q = split(CFL[c] " " CAG[c], u, " "); for (j = 1; j <= q; j++) if (u[j] + 0 < fs) fs = u[j] + 0; CFS[c] = fs
    fw = ""; ft = ""; q = split(CFL[c], u, " "); for (j = 1; j <= q; j++) { fw = fw (fw == "" ? "" : "; ") u[j] " " FW[u[j]]; ft = ft (ft == "" ? "" : ",") u[j] }
    q = split(CAG[c], u, " "); for (j = 1; j <= q; j++) { if (hasw(CFL[c], u[j])) continue; fw = fw (fw == "" ? "" : "; ") u[j] " " FW[u[j]] " (the agent's reading" (RDW[id, u[j]] != "" ? ": " RDW[id, u[j]] : "") ")"; ft = ft (ft == "" ? "" : ",") u[j] "*" }
    CFLW[c] = (fw == "" ? "none" : fw); CFLT[c] = (ft == "" ? "-" : ft)
    # size: the cheapest check that would settle it; the agent may change it
    CSZ[c] = (CREAL[c] ? "real" : (CF[c] == "T" ? "probe" : "read")); if (RDS[id] != "") CSZ[c] = RDS[id]
    CMN[c] = 0; q = split(mods, u, " "); for (j = 1; j <= q; j++) if (hasw(MYMODS, u[j])) CMN[c] = 1
    CTD[c] = (t != "" && MYTOK != "" && THOLD[t] == MYTOK); CAL[c] = (hasw(CFL[c], 1) || hasw(CFL[c], 2) || hasw(CFL[c], 4))
    CSC[c] = (CMN[c] || CTD[c] || CAL[c] || mods == "")
    # Decide (DR-6): only on an open ticket of the watch note's DevAgent, for its engineer, in GitHub auto
    if (MODE == "manual") { CDOK[c] = 0; CDW[c] = "GitHub manual: the dev side is the team's own" } else if (t == "") { CDOK[c] = 0; CDW[c] = "it sits on no ticket" }
    else if (TKS[t] != "open" || (TPR[t] != "" && PST[TPR[t]] == "MERGED")) { CDOK[c] = 0; CDW[c] = "#" t " is no longer open" } else if (THOLD[t] != MYTOK || MYTOK == "") { CDOK[c] = 0; CDW[c] = "#" t " is another DevAgent's ticket (" (THOLD[t] == "" ? "none holds it" : "dev-" THOLD[t]) ")" }
    else if (MYENG != LOGIN) { CDOK[c] = 0; CDW[c] = LOGIN " is not DevAgent " DEV "'s engineer" } else { CDOK[c] = 1; CDW[c] = "" }
    # when it changed: its sources' newest time, or the refresh that first saw its words change
    sg = CW[c] "|" CWHY[c] "|" CHLD[c] "|" CSTR[c] "|" CMOV[c] "|" CFLT[c]; gsub(/\t/, " ", sg); ch = CTM[c]
    if (id in SG) { if (SG[id] != sg) { NSGT[id] = NOW } else NSGT[id] = SGT[id] } else NSGT[id] = ""; NSG[id] = sg; ch = mx(ch, NSGT[id]); CCH[c] = ch
    cs = "none"; ct = ""; for (i = 1; i <= NCK; i++) if (KI[i] == id && KT[i] >= ch && KT[i] >= ct) { cs = KV[i]; ct = KT[i] } CCS[c] = cs; CHID[c] = (cs == "fine" || cs == "raised")
    CNEW[c] = (MYLAST == "" || ch > MYLAST)
    # the family's questions, each with the record's answer beside it (EW-2)
    f0 = CF[c]; QN[c] = 0
    if (f0 == "P") { aq(c, "Is the default what a user would expect?", CWHY[c]); aq(c, "Did the owner ever see it?", CPROP[c] ? "no: a default ViD chose (origin: proposal)" : (substr(id, 1, 2) == "q#" ? (CQA[c] ? "answered: " CANS[c] : "not answered") : "in the spec (DECISIONS.md)")); aq(c, "What harm if it is wrong?", CBND[c]) }
    else if (f0 == "B") { aq(c, "Is the reason sound against the alternatives?", CWHY[c]); aq(c, "Does it fit the spec's decisions on the same items?", COVL[c]); aq(c, "Is it held by a row?", CHLD[c]); aq(c, "Can it be undone?", CUND[c]) }
    else if (f0 == "T") { aq(c, "What does the real thing do that the stand-in does not?", CW[c]); aq(c, "Would the row fail against the real thing?", CHLD[c]) }
    else if (f0 == "A") { aq(c, "Was the limit or the note it right to let through?", CWHY[c]); aq(c, "What would show it was not?", CHLD[c]) }
    else aq(c, "Is there evidence the owner lacks for this ruling?", CCHK[c]) }
  # the rank, with no score: the strongest flag, a doubt first within it, the engineer's own modules, the most dependents, the newest
  for (c = 1; c <= NC; c++) RK[c] = c; for (i = 2; i <= NC; i++) { x = RK[i]; j = i - 1; while (j >= 1 && before(x, RK[j])) { RK[j + 1] = RK[j]; j-- } RK[j + 1] = x }
  if (MODE_ == "trace") { trace(ARG); if (!TRN) { print "ViD watch: no card, commit, row, requirement or step " ARG > "/dev/stderr"; exit 1 } for (i = 1; i <= TRN; i++) print TRL[i]; exit }
  if (MODE_ == "reach") { reach(ARG, 1); if (!RE_OK) { print "ViD watch: no card, step or module " ARG > "/dev/stderr"; exit 1 } exit }
  if (MODE_ == "views") { console(); exit }
  for (c = 1; c <= NC; c++) { FC[CF[c]]++; if (CFLT[c] != "-") FLG++ } for (i = 1; i <= NCK; i++) KC[KV[i]]++
  printf "cards %d — P %d, B %d, T %d, A %d, O %d; flagged %d; checks %d (fine %d, doubt %d, raised %d)\n", NC, FC["P"], FC["B"], FC["T"], FC["A"], FC["O"], FLG, NCK, KC["fine"], KC["doubt"], KC["raised"] > OUTSUM
  for (i = 1; i <= NC; i++) { c = RK[i]; printf "%s", CI[c] > OUTC; for (j = 1; j <= 31; j++) printf "\t%s", fld(c, j) > OUTC; printf "\n" > OUTC
    trace(CI[c]); for (j = 1; j <= TRN; j++) print CI[c] "\t" TRL[j] > OUTT; reach(CI[c], 0); print CI[c] "\t" RE_R "\t" RE_S "\t" RE_M "\t" RE_T "\t" RE_D > OUTR
    if (!CHID[c]) { trail(c, i); print cardj(c, i) > OUTK } }
  for (id in NSG) print id "\t" NSG[id] "\t" NSGT[id] > OUTS
  console() }
function aq(c, q, a) { QN[c]++; QQ[c, QN[c]] = q; QA[c, QN[c]] = a }
function before(x, y) { if (CFS[x] != CFS[y]) return CFS[x] < CFS[y]; if ((CCS[x] == "doubt") != (CCS[y] == "doubt")) return CCS[x] == "doubt"; if (CMN[x] != CMN[y]) return CMN[x] > CMN[y]
  if (CDP[x] != CDP[y]) return CDP[x] > CDP[y]; if (CCH[x] != CCH[y]) return CCH[x] > CCH[y]; return CI[x] < CI[y] }
function fld(c, j) { if (j == 1) return CF[c]; if (j == 2) return CW[c]; if (j == 3) return CWHO[c]; if (j == 4) return CWHY[c]; if (j == 5) return CWHEN[c]; if (j == 6) return CBND[c]; if (j == 7) return CHLD[c]
  if (j == 8) return CUND[c]; if (j == 9) return CMOV[c]; if (j == 10) return COVL[c]; if (j == 11) return CSTR[c]; if (j == 12) return CCHK[c]; if (j == 13) return CFLT[c]; if (j == 14) return CFLW[c]
  if (j == 15) { split(CM[c], u, " "); return u[1] } if (j == 16) return CSZ[c]; if (j == 17) return CCS[c]; if (j == 18) return CHID[c]; if (j == 19) return CSC[c]; if (j == 20) return CMN[c]; if (j == 21) return CTD[c]
  if (j == 22) return CNEW[c]; if (j == 23) return CT[c]; if (j == 24) return (CT[c] != "" ? TSTAGE[CT[c]] : ""); if (j == 25) return CM[c]; if (j == 26) return CAL[c]; if (j == 27) return CDOK[c]; if (j == 28) return CDW[c]
  if (j == 29) return CCOM[c]; if (j == 30) return CP[c]; if (j == 31) return CR[c] }
AWK
}
bp5() { cat <<'AWK'
# EW-2: trace <card | commit | ROW | REQ | step>, a link a line with its source, `missing` where no record gives one
function tl(s) { TRL[++TRN] = s }
function prl(p) { if (p == "" || !(p in PS)) { tl("pull request: missing"); return } tl("pull request: #" p " " (PST[p] == "MERGED" ? "merged" : "open") ", heads " nwords(HD[p]) ": " HD[p] ", Decisions " (PST[p] == "MERGED" ? "at the merge" : "now") ": " PDN[p] " lines — #" p) }
function tkl(t, src) { if (t == "") { tl("ticket: missing"); return } tl("ticket: " tkwords(t) " — ticket #" t "'s " src) }
function onl(s,   d, a, n, i, t) { if (s == "") return; d = dependents(s); n = split(d, a, " "); srt(a, n); for (i = 1; i <= n; i++) { t = STEPT[a[i]]
    if (t != "") tl("→ #" t " " a[i] ", " (merged(a[i]) ? "merged" : "open") " — ticket #" t "'s step line"); else tl("→ " a[i] " (not published) — the board's step line") } }
function srt(a, n,   i, j, x) { for (i = 2; i <= n; i++) { x = a[i]; j = i - 1; while (j >= 1 && a[j] > x) { a[j + 1] = a[j]; j-- } a[j + 1] = x } }
function comml(p, i) { tl("commit: " short(PCO[p, i]) " Role: " (PRL[p, i] == "" ? "not found" : PRL[p, i]) " — the commits of #" p) }
function trace(x,   c, p, i, j, d, t, s, y, z, a, n, k, ok, w) { TRN = 0
  if (x in IDX) { c = IDX[x]; p = CP[c]; t = (CT[c] != "") ? CT[c] : CQT[c]; if (p == "" && CT[c] != "") p = TPR[CT[c]]
    if (x ~ /^D-/) tl("decision: " x " " CW[c] " — DECISIONS.md at the export " short(M["export"])); else { d = ""; for (k = 1; k <= NC; k++) if (CI[k] ~ /^D-/ && CW[k] == CW[c] && k != c) d = CI[k]; if (d != "" && (CF[c] == "B" || CF[c] == "P")) tl("decision: " d " " CW[c] " — DECISIONS.md at the export " short(M["export"])); else tl("decision: missing") }
    ok = 0; if (p != "" && (CF[c] == "B" || CF[c] == "P")) { for (i = 1; i <= PCN[p]; i++) { n = split(PCM[p, i], a, "\036"); for (j = 1; j <= n; j++) if (a[j] ~ /^Decisions: /) { y = substr(a[j], 12); sub(/ [|] why:.*/, "", y); if (tr(y) == CW[c]) ok = i } } }
    else if (p != "" && CCOM[c] != "") { for (i = 1; i <= PCN[p]; i++) if (PCO[p, i] == CCOM[c]) ok = i }
    if (ok) comml(p, ok); else tl("commit: missing"); prl(p); tkl(t, (CT[c] == "" && t != "") ? "Decisions" : "body")
    s = CWHY[c] " " CTXT[c]; z = 0; while (match(s, /(A|REQ)-[0-9]+/)) { y = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH); if (y in DONE_) continue; DONE_[y] = 1
      for (k in ANN) for (i = 1; i <= ANN[k]; i++) if (index(ANS[k, i], y " ") == 1) { w = ANS[k, i]; sub(/^[^ ]+ *[|]? */, "", w); tl("rests on: " y " " w " — ticket #" k "'s answers"); z = 1 }
      for (k in TREQ) if (hasw(TREQ[k], y)) { tl("rests on: " y " — ticket #" k "'s requirements"); z = 1 } } delete DONE_
    if (!z) tl("rests on: missing")
    n = split(COVL[c], a, "; "); if (COVL[c] != "none") for (i = 1; i <= n; i++) tl("↔ " a[i] " — the rows both name"); onl(stepof(c)); return }
  if (x ~ /^[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]+$/) { for (p in PS) for (i = 1; i <= PCN[p]; i++) if (index(PCO[p, i], x) == 1) { comml(p, i); prl(p); tkl(PT[p], "body"); onl(TSTEP[PT[p]]); return } return }
  if (x ~ /^(ROW|RULE)-[0-9]+$/) { for (t in TROWS) if (hasw(TROWS[t], x)) { tkl(t, "rows"); prl(TPR[t]); onl(TSTEP[t]) } return }
  if (x ~ /^REQ-[0-9]+$/) { for (t in TREQ) if (hasw(TREQ[t], x)) { tkl(t, "requirements"); prl(TPR[t]); onl(TSTEP[t]) } return }
  if (x in BO || x in STEPT) { t = STEPT[x]; if (t != "") { tkl(t, "body"); prl(TPR[t]) } else tl("ticket: missing — the board's step line names none"); onl(x) } }
# EW-2: reach <card | step | module>: rows bound and on a stand-in; merged tickets that build on it; open and unpublished steps that will; modules depending
function reach(x, pr,   c, rows, mods, st, d, a, n, i, s, t, set, y, m, b, j) { rows = ""; mods = ""; st = ""; RE_R = 0; RE_S = 0; RE_M = 0; RE_T = 0; RE_D = 0; RE_OK = 1
  if (x in IDX) { c = IDX[x]; rows = CR[c]; mods = CM[c]; st = stepof(c) } else if (x in BO || x in STEPT) { st = x; t = STEPT[x]; rows = (t != "" ? TROWS[t] : ""); mods = STMOD[x] }
  else if (x in DEP || hasw(MODSALL(), x)) { mods = x; for (t in TMOD) if (hasw(TMOD[t], x)) rows = rows " " TROWS[t]; n = 0; for (s in STMOD) if (hasw(STMOD[s], x)) set = set " " s } else { RE_OK = 0; return }
  n = split(tr(rows), a, " "); rows = ""; for (i = 1; i <= n; i++) rows = addw(rows, a[i]); RE_R = nwords(rows); n = split(rows, a, " "); for (i = 1; i <= n; i++) if (a[i] in SR) RE_S++
  d = ""; if (st != "") d = dependents(st); else { n = split(tr(set), a, " "); for (i = 1; i <= n; i++) { y = dependents(a[i]); m = split(y, b, " "); for (j = 1; j <= m; j++) if (!hasw(set, b[j])) d = addw(d, b[j]) } }
  n = split(d, a, " "); RML = ""; RTL = ""; for (i = 1; i <= n; i++) if (merged(a[i])) { RE_M++; RML = addw(RML, a[i]) } else { RE_T++; RTL = addw(RTL, a[i]) }
  RE_D = nwords(deps(mods)); if (pr) { printf "rows %d (on a stand-in %d) · merged on it %d · steps to come %d · modules depending %d\n", RE_R, RE_S, RE_M, RE_T, RE_D
    if (RML != "") print "merged on it: " RML; if (RTL != "") print "to come: " RTL; if (deps(mods) != "") print "depending: " deps(mods) } }
function MODSALL(   s, o) { o = ""; for (s in STMOD) o = o " " STMOD[s]; return o }
AWK
}
bp6() { cat <<'AWK'
# EW-6: the console's file, its common form, written whole (the shell renames it into place)
function J(s) { printf "%s", s > OUTJ }
function rolew(r) { return (r == "TA" ? "test-author" : r == "BU" ? "builder" : r == "FX" ? "fixer" : r == "TM" ? "test-manager" : r == "AN" ? "analyst" : r == "GR" ? "grader" : r == "SR" ? "sorter" : r == "DP" ? "deployer" : tolower(r)) }
function nrec(t, re,   i, f) { f = "tickets/" t ".txt"; for (i = 1; i <= NTN[f]; i++) if (NTL[f, i] ~ re) return 1; return 0 }
function console(   i, j, k, c, t, p, n, a, g, m, x, y, o, cnt, rs, nw, NL, LG, LT, ln, sav, beh, why, ok) {
  J("{\"format\":1,\"written\":" js(NOW) (MODE_ == "views" ? "" : ",\"cardsDir\":" js(CDIR)) ",\"mode\":" js(MODE) ",\"name\":" js(MODE == "manual" ? "" : DEV) ",\"login\":" js(LOGIN) ",\"lanes\":" jarr(MYMODS, " ") ",\"keeps\":" js(MYENG) ",\"project\":" js(M["repo"]))
  y = ""; for (i = 1; i <= NBST; i++) if (BSS[i] != "closed" && BSS[i] != "later" && y == "") y = "stage " BSN[i] ", " BSNM[i]; J(",\"stage\":" js(y) ",\"about\":" js(BRUN) ",\"projectRight\":" jb(WPJ[LOGIN] || (LEAD != "" && LOGIN == LEAD)))
  # the notes chip: the notes branch's newest commit; behind while a `vid: notes not saved` of this DevAgent stands with no later saved
  beh = 0; why = ""; lt = ""; for (t in TK) for (k = 1; k <= CNN[t]; k++) { y = fline(CB[t, k]); if (index(y, "vid: notes not saved " (MYTOK == "" ? "-" : MYTOK) " ") == 1 && CC[t, k] > lt) { lt = CC[t, k]; beh = 1; why = y; sub(/^vid: notes not saved [^ ]+ — /, "", why) } }
  for (t in TK) for (k = 1; k <= CNN[t]; k++) if (fline(CB[t, k]) == "vid: notes saved " (MYTOK == "" ? "-" : MYTOK) && CC[t, k] > lt) { beh = 0; why = "" }
  J(",\"notes\":{\"saved\":" js(M["saved"]) ",\"behind\":" jb(beh) ",\"why\":" js(why) "}")
  # this DevAgent's tickets: the holder label's
  NT0 = 0; for (t in TK) if (MODE != "manual" && MYTOK != "" && THOLD[t] == MYTOK) MYT[++NT0] = t
  for (i = 2; i <= NT0; i++) { x = MYT[i]; j = i - 1; while (j >= 1 && tkbefore(x, MYT[j])) { MYT[j + 1] = MYT[j]; j-- } MYT[j + 1] = x }
  held = NT0; opn = 0; mrg = 0; for (i = 1; i <= NT0; i++) { t = MYT[i]; if (TKS[t] == "open") opn++; if (TPR[t] != "" && PST[TPR[t]] == "MERGED") mrg++ }
  na = NTN["agents.txt"]; nr = 0; RUNS = ""; for (id in NEWI) { x = NEWI[id]; k = runof(x); if (k != "") { nr++; RUNS = RUNS "\001" x } }
  live()
  nq = 0; nqa = 0; for (i = 1; i <= NT0; i++) { t = MYT[i]; qof(t); if (TPR[t] != "") qof(TPR[t]) }
  lost = 0; for (f in NTF) for (i = 1; i <= NTN[f]; i++) if (NTL[f, i] ~ /^lost /) lost++
  nw = 0; if (MODE_ != "views") for (c = 1; c <= NC; c++) if (CNEW[c] && !CHID[c]) nw++
  J(",\"counts\":{\"held\":" held ",\"open\":" opn ",\"merged\":" mrg ",\"mergedOf\":" held ",\"agents\":" (na + LAN) ",\"runs\":" (nr + LRN) ",\"testMinutes\":" int(TSEC / 60 + 0.5) ",\"questions\":" nq ",\"answered\":" nqa ",\"lost\":" lost ",\"newForYou\":" nw "}")
  o = LSTW; for (i = 1; i <= NT0; i++) { t = MYT[i]; if (TKS[t] == "open") o = o (o == "" ? "" : "\001") TSTEP[t] " on #" t ": " tkstate(t) } J(",\"now\":" jarr(o, "\001"))
  o = ""; for (i = 1; i <= NBS; i++) { s = BSI[i]; if (BSSt[s] != "after") continue; m = split(STMOD[s], g, " "); ok = 0; for (j = 1; j <= m; j++) if (hasw(MYMODS, g[j])) ok = 1; if (ok) o = o (o == "" ? "" : "\001") s " " (BSWT[s] != "" ? BSWT[s] : "after " BO[s]) } J(",\"next\":" jarr(o, "\001"))
  J(",\"tickets\":["); for (i = 1; i <= NT0; i++) { t = MYT[i]; p = TPR[t]; J((i > 1 ? "," : "") "{\"step\":" js(TSTEP[t]) ",\"ticket\":" t ",\"pr\":" (p == "" ? "null" : p) ",\"title\":" js("the step " TSTEP[t]) ",\"state\":" js(tkstate(t)) ",\"rungs\":[")
    rungs(t); for (j = 1; j <= 11; j++) J((j > 1 ? "," : "") "{\"name\":" js(RGN[j]) ",\"done\":" jb(RGD[j]) ",\"now\":" jb(RGW[j]) ",\"note\":" js(RGT[j]) "}")
    J("],\"facts\":" js((p != "" ? "heads " nwords(HD[p]) " · not yet " PNY[p] " · " : "") "rows " TROWS[t]) "}") } J("]")
  J(",\"agents\":["); k = 0; for (i = 1; i <= LAN; i++) J((k++ ? "," : "") "{\"agent\":" js(rolew(LAR[i]) "-" (na + i)) ",\"ticket\":" (LAT[i] ~ /^[0-9]+$/ ? LAT[i] : "null") ",\"job\":" js((LAT[i] ~ /^[0-9]+$/ ? "#" LAT[i] " " : "") rolew(LAR[i])) ",\"min\":\"running\",\"outcome\":" js("started " timeof(LAS[i])) "}")
  for (i = NTN["agents.txt"]; i >= 1; i--) { m = split(NTL["agents.txt", i], g, "\t"); if (m < 4) continue
    J((k++ ? "," : "") "{\"agent\":" js(rolew(g[1]) "-" i) ",\"ticket\":" (g[2] ~ /^[0-9]+$/ ? g[2] : "null") ",\"job\":" js("#" g[2] " " rolew(g[1])) ",\"min\":" js(sprintf("%.1f", g[4] / 60)) ",\"outcome\":" js(g[6] == "time-limit" ? "stopped at its time limit" : "ended, " g[5] " turns") "}") } J("]")
  J(",\"runs\":["); k = 0; for (i = 1; i <= LRN; i++) { x = runof(LRA[i]); J((k++ ? "," : "") "{\"report\":" js(LRF[i]) ",\"kind\":" js(x != "" ? x : LRA[i]) ",\"min\":\"running\",\"result\":" js("running since " timeof(LRS[i])) "}") }
  n = split(substr(RUNS, 2), a, "\001"); for (i = 1; i <= n; i++) J((k++ ? "," : "") "{\"report\":" js(a[i]) ",\"kind\":" js(runof(a[i])) ",\"min\":" js(a[i] in RSEC ? sprintf("%.1f", RSEC[a[i]] / 60) : "") ",\"result\":" js(runres(a[i])) "}"); J("]")
  # the log: this DevAgent's work as GitHub shows it, newest first
  NL = 0; for (i = 1; i <= NT0; i++) { t = MYT[i]; logof(t); if (TPR[t] != "") { logof(TPR[t]); if (PST[TPR[t]] == "MERGED") { NL++; LT[NL] = PUP[TPR[t]]; LG[NL] = "#" TPR[t] " merged (" TSTEP[t] ")" } } }
  for (i = 2; i <= NL; i++) { x = LT[i]; y = LG[i]; j = i - 1; while (j >= 1 && LT[j] < x) { LT[j + 1] = LT[j]; LG[j + 1] = LG[j]; j-- } LT[j + 1] = x; LG[j + 1] = y }
  J(",\"log\":["); for (i = 1; i <= NL && i <= 50; i++) J((i > 1 ? "," : "") "{\"day\":" js(dayof(LT[i])) ",\"time\":" js(timeof(LT[i])) ",\"text\":" js(LG[i]) "}"); J("],\"logMore\":" (NL > 50 ? NL - 50 : 0))
  J(",\"questions\":["); for (i = 1; i <= NQ; i++) J((i > 1 ? "," : "") "{\"state\":" js(QS_[i]) ",\"ticket\":" QT_[i] ",\"role\":" js(QR_[i]) ",\"text\":" js(QX_[i]) "}"); J("],\"questionsMore\":0")
  J(",\"standIns\":["); k = 0; for (i = 1; i <= NT0; i++) { p = TPR[MYT[i]]; if (p != "") for (j = 1; j <= SIN[p]; j++) J((k++ ? "," : "") "{\"kind\":\"stand-in\",\"text\":" js(SIT[p, j] " (#" p ")") "}")
    f = "tickets/" MYT[i] ".txt"; for (j = 1; j <= NTN[f]; j++) if (NTL[f, j] ~ /^(workaround|change): /) { x = NTL[f, j]; y = x; sub(/:.*/, "", y); sub(/^[a-z]+: /, "", x); J((k++ ? "," : "") "{\"kind\":" js(y) ",\"text\":" js(x " (#" MYT[i] ")") "}") } } J("]")
  # LIVE-PANELS §7: the cards are the file's last field, added by the shell (cardsin), which cuts the list by its bytes
  J(",\"hours\":2"); boardj(); formj(); if (MODE_ == "views") J(",\"cards\":[]}\n") }
# trail <card> <k> (LIVE-PANELS §7): a card's trace and questions in a file of their own, <k>.json in the folder console.json names; trace ran
function trail(c, k,   o, i, f) { f = OUTD "/" k ".json"; o = "{\"trace\":["; for (i = 1; i <= TRN; i++) o = o (i > 1 ? "," : "") js(TRL[i])
  o = o "],\"questions\":["; for (i = 1; i <= QN[c]; i++) o = o (i > 1 ? "," : "") "{\"q\":" js(QQ[c, i]) ",\"a\":" js(QA[c, i]) "}"; print o "]}" > f; close(f) }
# BL2-1 D2: what DevAgent posts of its own machine, from its notes: live.txt's state (LSTW, Happening now's first line), its agents
# (LAR role, LAT ticket, LAS started) and runs (LRF folder, LRA ask, LRS started) going now, none under state stopped; runs.txt's seconds,
# every line's summed (TSEC, its `before` fold too) and each report's (RSEC)
function live(   i, g, m, f, w) { LSTW = ""; LAN = 0; LRN = 0; TSEC = 0; LST = ""
  for (i = 1; i <= NTN["live.txt"]; i++) { m = split(NTL["live.txt", i], g, "\t"); if (g[1] == "state" && m >= 3) { LST = g[2]; w = (m >= 4 && g[4] != "-") ? g[4] : ""
      LSTW = (LST == "stopped") ? "DevAgent stopped at " when(g[3]) (w != "" ? ": " w : "") : "DevAgent " LST " since " when(g[3]) } }
  for (i = 1; i <= NTN["live.txt"]; i++) { if (LST == "stopped") break; m = split(NTL["live.txt", i], g, "\t")
    if (g[1] == "agent" && m >= 4) { LAN++; LAR[LAN] = g[2]; LAT[LAN] = g[3]; LAS[LAN] = g[4] }
    if (g[1] == "run" && m >= 4) { LRN++; LRF[LRN] = g[2]; LRA[LRN] = g[3]; LRS[LRN] = g[4] } }
  f = "runs.txt"; for (i = 1; i <= NTN[f]; i++) { m = split(NTL[f, i], g, "\t"); if (g[1] == "before" && m >= 3) { TSEC += g[3]; continue } if (m < 6) continue
    TSEC += g[6]; if (g[3] != "-" && g[3] != "") RSEC[g[3]] = g[6] } }
function when(t) { return dayof(t) " " timeof(t) }
function tkbefore(x, y) { if ((TKS[x] == "open") != (TKS[y] == "open")) return TKS[x] == "open"; return x + 0 > y + 0 }
function tkstate(t,   p) { p = TPR[t]; if (p == "") return "claimed"; if (PST[p] == "MERGED") return "merged"; if (PASK[p] != "" && PASK[p] > PDT[p]) return "asking"; return "building" }
function rungs(t,   p, i, j, k, l, ld) { p = TPR[t]; split("Claimed,Environment,Tests first,Red run,Builder,Tests untouched,Head run,Planted fault,Grade,Ask,Merged", RGN, ",")
  for (i = 1; i <= 11; i++) { RGD[i] = 0; RGW[i] = 0; RGT[i] = "" }
  for (k = 1; k <= CNN[t]; k++) if (fline(CB[t, k]) ~ /^vid: claimed/) RGD[1] = 1
  RGD[2] = nrec(t, "^environment"); RGD[6] = nrec(t, "^tests untouched"); RGD[8] = nrec(t, "^planted fault")
  if (p != "") for (i = 1; i <= PCN[p]; i++) { if (PRL[p, i] == "TA") { RGD[3] = 1; RGT[3] = substr(PCO[p, i], 1, 4) } if (PRL[p, i] == "BU") { RGD[5] = 1; RGT[5] = substr(PCO[p, i], 1, 4) } }
  if (RED[t] != "") { RGD[4] = 1; RGT[4] = RED[t] } if (p != "" && HRN[p] > 0) { RGD[7] = 1; RGT[7] = HRN[p] "" } if (p != "" && GRADE[p] != "") RGD[9] = 1; if (p != "" && PASK[p] != "") RGD[10] = 1
  if (p != "" && PST[p] == "MERGED") { RGD[11] = 1; RGT[11] = substr(PMG[p], 1, 4) }
  ld = 0; for (i = 1; i <= 11; i++) if (RGD[i]) ld = i; if (!RGD[11] && ld < 11) RGW[ld + 1] = 1 }
function runof(x,   t, p) { if (x ~ /^red-/) { t = x; sub(/^red-/, "", t); sub(/-.*/, "", t); return (THOLD[t] == MYTOK && MYTOK != "") ? "#" t " red run" : "" }
  if (x ~ /^(pr|grade-pr|sort-pr)-/) { p = x; sub(/^(grade-|sort-)?pr-/, "", p); sub(/-.*/, "", p); t = PT[p]; if (t == "" || THOLD[t] != MYTOK || MYTOK == "") return ""
    return "#" t (x ~ /^grade/ ? " grade" : x ~ /^sort/ ? " sort" : " head run") } return "" }
function runres(x,   n, i, y, o) { o = ""; if (x ~ /^grade/) { n = 0; for (i = 1; i <= RLN[x, "grade.txt"]; i++) if (RL[x, i] ~ /^finding: /) n++; return n " findings" }
  if (x ~ /^sort/) return RLN[x, "sorted.txt"] - 2 " lines sorted"; for (i = 1; i <= RLN[x, "results.txt"]; i++) { y = RL[x, i]; if (y ~ /^stand-in: /) o = "a stand-in"; if (y ~ /^rows: /) o = y } return (o == "" ? "reported" : o) }
function qof(n,   k, y, an, j, g, m, rl) { for (k = 1; k <= CNN[n]; k++) { y = fline(CB[n, k]); if (!isq(y)) continue
    an = 0; for (j = 1; j <= CNN[n]; j++) if (fline(CB[n, j]) == "RM: " y || j > k && fline(CB[n, j]) == "DM: withdrawn \"" y "\"") an = 1; nq++; if (an) nqa++; NQ++; QS_[NQ] = (an ? "answered" : "waiting"); QT_[NQ] = (n in TK) ? n : PT[n]
    m = split(CB[n, k], g, "\036"); rl = ""; for (j = 1; j <= m; j++) if (rl == "" && match(g[j], /(^|[^A-Z])(TA|BU|FX|TM|AN|DM)([^A-Z]|$)/)) { rl = substr(g[j], RSTART, RLENGTH); gsub(/[^A-Z]/, "", rl) } QR_[NQ] = rl; QX_[NQ] = y } }
function logof(n,   k, y) { for (k = 1; k <= CNN[n]; k++) { y = fline(CB[n, k]); if (y ~ /^(vid|DM): / && y !~ /^vid: (watch|probe)/) { NL++; LT[NL] = CC[n, k]; LG[NL] = "#" n " " y } } }
# cardj <card> <k>: its line of the console's file; reach ran for it
function cardj(c, kn,   o, i, n, a, k, t, p, e, y, x, rp, z) { o = "{\"id\":" js(CI[c]) ",\"k\":" js(kn "") ",\"family\":" js(CF[c]) ",\"what\":" js(CW[c]) ",\"who\":" js(CWHO[c]) ",\"why\":" js(CWHY[c]) ",\"when\":" js(CWHEN[c]) ",\"binds\":" js(CBND[c]) ",\"held\":" js(CHLD[c])
  o = o ",\"undo\":" js(CUND[c]) ",\"moved\":" js(CMOV[c]) ",\"overlaps\":" js(COVL[c]) ",\"struggle\":" js(CSTR[c]) ",\"checked\":" js(CCHK[c]) ",\"flags\":["; k = 0
  n = split(CFL[c], a, " "); for (i = 1; i <= n; i++) o = o (k++ ? "," : "") "{\"n\":" a[i] ",\"words\":" js(FW[a[i]]) ",\"agent\":false}"
  n = split(CAG[c], a, " "); for (i = 1; i <= n; i++) if (!hasw(CFL[c], a[i])) o = o (k++ ? "," : "") "{\"n\":" a[i] ",\"words\":" js(FW[a[i]]) ",\"agent\":true}"
  split(CM[c], a, " "); o = o "],\"module\":" js(a[1]) ",\"size\":" js(CSZ[c]) ",\"isNew\":" jb(CNEW[c]) ",\"mine\":" jb(CMN[c]) ",\"thisDevAgent\":" jb(CTD[c]) ",\"allLanes\":" jb(CAL[c]) ",\"checkedState\":" js(CCS[c])
  o = o ",\"decide\":{\"ok\":" jb(CDOK[c]) ",\"why\":" js(CDW[c]) "},\"reach\":{\"rows\":" RE_R ",\"onStandIn\":" RE_S ",\"merged\":" RE_M ",\"toCome\":" RE_T ",\"modules\":" RE_D "},\"decisions\":["
  # the EN: decisions on its ticket or pull request, and DevAgent's reply to each
  t = CT[c]; p = CP[c]; if (p == "" && t != "") p = TPR[t]; k = 0; for (z = 1; z <= 2; z++) { e = (z == 1) ? t : p; if (e == "" || (z == 2 && p == t)) continue
    for (i = 1; i <= CNN[e]; i++) { y = fline(CB[e, i]); if (y !~ /^EN: decision /) continue; n = split(CB[e, i], a, "\036"); x = ""; for (rp = 1; rp <= n; rp++) if (a[rp] ~ /^by: /) x = substr(a[rp], 5)
      rp = ""; for (n = 1; n <= CNN[e]; n++) { if (fline(CB[e, n]) == "DM: taken \"" y "\"") rp = "taken"; if (fline(CB[e, n]) == "DM: not taken \"" y "\"" && rp == "") rp = "not taken" }
      split(CB[e, i], a, "\036"); o = o (k++ ? "," : "") "{\"key\":" js(substr(y, 14)) ",\"text\":" js(a[2]) ",\"by\":" js(x) ",\"reply\":" js(rp) "}" } }
  o = o "],\"probes\":["; k = 0; for (i = PBN[CI[c]]; i >= 1; i--) o = o (k++ ? "," : "") "{\"link\":" js(PBL[CI[c], i]) ",\"attempt\":" (PBK[CI[c], i] + 0) ",\"observed\":" js(PBO[CI[c], i]) ",\"on\":" js(PBW[CI[c], i]) "}"
  return o "],\"commit\":" js(CCOM[c]) "}" }
function boardj() { if (BON == "") { J(",\"board\":null"); return } J(",\"board\":" bdjson(M["repo"])) }
function formj(   i, k, f, a, n, fk) { if (FMID == "") { J(",\"form\":null"); return } k = 0; for (i = 1; i <= FMKN; i++) if (!FMK[FMKO[i]]) k++
  J(",\"form\":{\"id\":" js(FMID) ",\"state\":" js(FMS) ",\"toFix\":" k ",\"fields\":{"); n = split("kind stage hold about saw promise breaks-if proposal evidence where same-as", a, " ")
  for (i = 1; i <= n; i++) { f = a[i]; fk = (f == "breaks-if") ? "breaksIf" : (f == "same-as") ? "sameAs" : f; J((i > 1 ? "," : "") "\"" fk "\":" (f == "about" ? jarr(FMF[f], ", ") : js(FMF[f]))) }
  J("},\"marks\":{"); for (i = 1; i <= FMKN; i++) { f = FMKO[i]; fk = (f == "breaks-if") ? "breaksIf" : (f == "same-as") ? "sameAs" : f; J((i > 1 ? "," : "") "\"" fk "\":{\"ok\":" jb(FMK[f]) ",\"why\":" js(FMW[f]) "}") } J("}}") }
AWK
}
# FP-P3 R6: lib.sh's one question test, isq, read from the lib.sh beside this script (as next.sh reads writer.sh's ptr), never copied
QUESF=$(sed -n "s/^QUESF='\(.*\)'\$/\1/p" "$(dirname "$0")/lib.sh" 2>/dev/null); [ -n "$QUESF" ] || die "lib.sh's question test (QUESF) could not be read beside this script"
# BL-B5: the board's one parse and the helpers it shares, lib/board.awk beside this script, read whole (next-page.sh console reads it too)
BDA=$(dirname "$0")/lib/board.awk; [ -f "$BDA" ] || die "the board's parse (lib/board.awk) could not be read beside this script"
BP=$(printf '%s\n' "$QUESF"; cat "$BDA"; bp1; bp2; bp3; bp4; bp5; bp6)
# the build, and the modes that read what it keeps
ins() { for f in readings sigs; do [ -f "$W/$f" ] || : > "$W/$f"; done; FF=''; [ ! -f "$W/form" ] || FF=$W/form
  [ -f "$RD/subs" ] || : > "$RD/subs"; [ -f "$RD/rtimes" ] || : > "$RD/rtimes"; [ -f "$RD/dtimes" ] || : > "$RD/dtimes"; set -- "$RD/meta" "$RD/subs" "$RD/rtimes" "$RD/dtimes" "$RD/issues" "$RD/comments" "$RD/prs" "$RD/reports" "$RD/notes" "$RD/spec" "$W/readings" "$W/sigs" $FF; printf '%s\n' "$@"; }
# cardsin <console.json without its cards> <the cards, one a line, in rank order> (LIVE-PANELS §7): the file whole, its cards last; past 3.5 MB
# the cards listed last are left out, and cardsMore counts them. It counts bytes, so under LC_ALL=C
cardsin() { LC_ALL=C awk -v m="3500000" 'FILENAME == ARGV[1] { n += length($0); printf "%s", $0; next } !h { h = 1; n += 40; printf ",\"cards\":[" }
    x || (n += length($0) + 1) > m { x++; next } { printf "%s%s", (k++ ? "," : ""), $0 } END { if (!h) printf ",\"cards\":["; printf "],\"cardsMore\":%d}\n", x }' "$1" "$2"; }
# LIVE-PANELS §7: each card's trace and questions are in .vid-watch/cards-<time>/, whole before the console.json that names it is put in
# place; the folder of the console.json before it is kept until the next build, for a panel that still draws it, and older ones removed
build() { [ -f "$RD/meta" ] || die 'nothing is read yet: run refresh first'; CD=cards-$(date -u '+%Y%m%dT%H%M%SZ')-$$; CP=$(head -c 400 "$W/console.json" 2>/dev/null | LC_ALL=C sed -n 's/.*"cardsDir":"\([^"]*\)".*/\1/p')
  mkdir "$W/$CD" || die 'the cards could not be built: their folder could not be made'; for f in cardlines cards trace reach sigs; do : > "$W/$f.new"; done   # each stands with no card too
  awk -v MODE_=build -v OUTC="$W/cards.new" -v OUTT="$W/trace.new" -v OUTR="$W/reach.new" -v OUTS="$W/sigs.new" -v OUTJ="$W/console.body" -v OUTK="$W/cardlines.new" -v OUTD="$W/$CD" -v CDIR="$CD" -v OUTSUM="$W/summary" "$BP" $(ins) \
    && cardsin "$W/console.body" "$W/cardlines.new" > "$W/console.json.new" || { rm -rf "${W:?}/${CD:?}"; die 'the cards could not be built'; }
  for f in cards trace reach sigs console.json; do mv "$W/$f.new" "$W/$f" || { rm -rf "${W:?}/${CD:?}"; die 'the cards could not be put in place'; }; done
  rm -f "$W/console.body" "$W/cardlines.new"; for d in "$W"/cards-*; do case ${d##*/} in "$CD"|"$CP") ;; *) rm -rf "${d:?}" ;; esac; done; }
amode() { [ -f "$RD/meta" ] || die 'nothing is read yet: run refresh first'; awk -v MODE_="$1" -v ARG="$2" "$BP" $(ins); }
# LIVE-PANELS §7: every read and every build of this folder is made under the one lock, views' own, one at a time
fresh() { vlock wait; rdgh; build; }
built() { vlock wait; build; }
# again <fresh|built> (LIVE-PANELS §7): the rebuild after a line already said: what was posted or kept stands, so one that could not run is a note
again() { if ! r_w=$("$1" 2>&1); then r_w=$(printf '%s\n' "$r_w" | grep . | tail -n 1 | sed 's/^ViD watch: //'); echo "the cards were not made again (${r_w:-the rebuild ended early}); the next refresh makes them"; fi; }
# BL2-1 D3.1-D3.3: views, ViD's read of every DevAgent's view from GitHub alone, run in ViD's folder for it (.vid/face/devagents/): one
# at a time (a lock, taken over from a dead process), held by --every, read again only when its key (the code repository's refs and
# the newest change of its issues and pull requests) moved; each view the console file refresh writes for that DevAgent read as its
# engineer, without readings, sigs or form, its cards empty, into <token>.json (`-.json` with no token). A failed read keeps every view
# and the last read, says `views unread — <why>` and keeps that line in `why` until the next good read. It posts nothing.
pst() { LC_ALL=C TZ=UTC0 ps -o lstart= -p "$1" 2>/dev/null; }
VL=$W/views.lock
# vdead: the lock's holder is gone (its pid dead, or another process's now), or it gave no pid for a minute
vdead() { _p=$(cat "$VL/pid" 2>/dev/null || true); _s=$(cat "$VL/stamp" 2>/dev/null || true)
  if [ -n "$_p" ]; then ! { kill -0 "$_p" 2>/dev/null && [ "$(pst "$_p")" = "$_s" ]; }; else [ -n "$(find "$VL" -maxdepth 0 -mmin +1 2>/dev/null)" ]; fi; }
# vtry: the lock taken, or a dead holder's taken over, by one at a time (views.lock.take), so that none takes it from the one just before
vtry() { mkdir "$VL" 2>/dev/null && return 0; vdead || return 1
  mkdir "$VL.take" 2>/dev/null || { [ -z "$(find "$VL.take" -maxdepth 0 -mmin +1 2>/dev/null)" ] || rmdir "$VL.take" 2>/dev/null; return 1; }
  _t=1; if vdead; then rm -rf "${VL:?}"; mkdir "$VL" 2>/dev/null && _t=0; fi; rmdir "$VL.take" 2>/dev/null; return "$_t"; }
# vlock [wait]: views' held lock is its answer; with wait (LIVE-PANELS §7), up to 3 minutes for it (VID_WATCH_WAIT, the self-test's)
vlock() { _w=0; until vtry; do [ -n "${1:-}" ] || { echo 'views unchanged — another views read holds the lock'; exit 0; }
    [ "$_w" -lt "${VID_WATCH_WAIT:-180}" ] || die "another read of this folder still ran after $_w s"; sleep 1; _w=$((_w + 1)); done
  trap 'rm -rf "$VL"' EXIT; echo $$ > "$VL/pid.t"; pst $$ > "$VL/stamp"; mv "$VL/pid.t" "$VL/pid"; }
# BL2-1 D3.3: every view built from the new read (read.new) into vw/new first; only once all are built are the read and each view file
# swapped in, so a view that fails to build leaves every view file and the last read as they were
vbuild() { _n=0; NR=$W/read.new; rm -rf "$W/vw/new"; mkdir -p "$W/vw/new"; : > "$W/vw/readings"; : > "$W/vw/sigs"
  while IFS='	' read -r dt dn de; do D=$NR/da/$dt
    awk -v MODE_=views -v OUTJ="$W/vw/new/$dt.json" "$BP" "$D/meta" "$NR/subs" "$NR/rtimes" "$NR/dtimes" "$NR/issues" "$NR/comments" "$NR/prs" "$NR/reports" "$D/notes" "$NR/spec" "$W/vw/readings" "$W/vw/sigs" \
      || die "the view of DevAgent $dn could not be built"
    _n=$((_n + 1)); done < "$NR/das"
  rm -rf "$RD"; mv "$NR" "$RD" || die 'the new read could not be put in place'; rm -rf "${PT:?}"
  for f in "$W"/vw/new/*.json; do [ -f "$f" ] || continue; mv "$f" "${f##*/}" || die "the view ${f##*/} could not be put in place"; done
  for f in *.json; do [ -f "$f" ] || continue; awk -F'\t' -v t="${f%.json}" '$1 == t { k = 1 } END { exit !k }' "$RD/das" || rm -f "$f"; done; VN=$_n; }
views() { EV=0; vu='usage: views [--every <seconds>] [--only <token>] [--kept]'
  while [ $# -gt 0 ]; do case $1 in --every) EV=${2:-}; case $EV in ''|*[!0-9]*) die "$vu" ;; esac; shift 2 ;; --only) ONLY=${2:-}; case $ONLY in ''|*[!a-z0-9-]*) die "$vu" ;; esac; shift 2 ;; --kept) KEPT=1; shift ;; *) die "$vu" ;; esac; done
  vlock; VIEWS=1
  die() { printf 'views unread — %s\n' "$*"; printf 'views unread — %s\n' "$*" > why; exit 1; }
  if [ "$EV" -gt 0 ] && [ -f "$W/views-at" ] && [ -f "$RD/meta" ] && [ $(( $(date +%s) - $(cat "$W/views-at") )) -lt "$EV" ]; then echo 'views unchanged'; return 0; fi
  # git's fetch bounded by a low-speed limit, as DevAgent's dev manager bounds its own
  if [ -z "${GIT_HTTP_LOW_SPEED_LIMIT:-}" ]; then GIT_HTTP_LOW_SPEED_LIMIT=1; export GIT_HTTP_LOW_SPEED_LIMIT; fi
  if [ -z "${GIT_HTTP_LOW_SPEED_TIME:-}" ]; then GIT_HTTP_LOW_SPEED_TIME=60; export GIT_HTTP_LOW_SPEED_TIME; fi
  # the key, two reads: the code repository's refs and the newest updated_at of its issues and pull requests
  VU=$(cat "$W/views-url" 2>/dev/null || true)
  if [ -z "$VU" ]; then VU=$(ghw repo view "$REPO" --json url --jq .url 2> "$W/views-err") && [ -n "$VU" ] || die "the code repository's address could not be read: $(head -n 1 "$W/views-err")"; echo "$VU" > "$W/views-url"; fi
  [ -d "$W/code.git" ] || git init -q --bare "$W/code.git" || die 'the local copy .vid-watch/code.git could not be made'
  G ls-remote "$VU" > "$W/views-refs" 2> "$W/views-err" || die "the code repository's branches could not be read: $(head -n 1 "$W/views-err")"
  VUP=$(ghw api "repos/$REPO/issues?state=all&sort=updated&direction=desc&per_page=1" --jq '.[0].updated_at // ""' 2> "$W/views-err") || die "GitHub could not be read (the newest change): $(head -n 1 "$W/views-err")"
  # LIVE-PANELS §5: less the views DevAgents post, each made from this same read, which would call for the next
  KEY="$(awk '$2 !~ /^refs\/heads\/vid-dev\/view-/' "$W/views-refs" | cksum) $VUP${ONLY:+ $ONLY}"
  # BL2-1 D3.3: a whole read of the comments 24 hours old or more (cfull) is never held by an unchanged key
  CFA=$(cat "$RD/cfull" 2>/dev/null || echo 0); case $CFA in ''|*[!0-9]*) CFA=0 ;; esac
  if [ -f "$RD/das" ] && [ "$KEY" = "$(cat "$W/views-key" 2>/dev/null)" ] && { [ -n "$KEPT" ] || [ $(( $(date +%s) - CFA )) -lt 86400 ]; } && ! cut -f1 "$RD/das" | while read -r dt; do [ -f "$dt.json" ] || echo x; done | grep -q x; then rm -f why; echo 'views unchanged'; return 0; fi
  rdgh; vbuild; printf '%s\n' "$KEY" > "$W/views-key"; date +%s > "$W/views-at"; rm -f why "$W/views-err"; echo "views $VN as of $(meta now)"; }
cardrow() { awk -F'\t' -v i="$1" '$1 == i { print; f = 1; exit } END { exit !f }' "$W/cards" 2>/dev/null; }
bline() { awk -F'\t' -v k="$1" '$1 == "board" { n = split($9, a, "\036"); for (i = 1; i <= n; i++) if (index(a[i], k ": ") == 1) { print substr(a[i], length(k) + 3); exit } }' "$RD/issues"; }
meta() { awk -F'\t' -v k="$1" '$1 == k { print $2; exit }' "$RD/meta"; }
stage() { bline counts | sed -n 's/^stage \([0-9][0-9]*\) .*/\1/p'; }
# the engineer's own log for the stage: found in the read (its first line, its author the login), else made, once
logno() { _s=$1; _n=$(awk -F'\t' -v l="$LOGIN" -v s="$_s" '$1 == "watch" && $4 == l && $3 == "open" { split($9, a, "\036"); if (a[1] == "vid: watch log " l " stage " s) { print $2; exit } }' "$RD/issues")
  [ -z "$_n" ] || { echo "$_n"; return 0; }; printf 'vid: watch log %s stage %s\n' "$LOGIN" "$_s" > "$W/post.body"
  _u=$(ghw issue create -R "$REPO" --title "watch log $LOGIN stage $_s" --label "$(meta prefix)watch" --body-file "$W/post.body") || die "the log for stage $_s could not be made"
  printf '%s\n' "$_u" | sed -n 's#.*/issues/\([0-9][0-9]*\).*#\1#p' | tail -n 1; }
# EW-3 check: the finding's form, a line a field
ckp() { cat <<'AWK'
function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
# a word with a / is a file path when it begins ./, ../ or ~/ or one of its parts is a word.ext; a / alone (A/B, a route) is not;
# the word is read less its leading marks (punctuation but . / ~, and typographic quotes)
function lead(x,   c, q) { do { c = x; for (q in TQ) if (index(x, q) == 1) x = substr(x, length(q) + 1); if (x != "" && substr(x, 1, 1) !~ /[.\/~]/ && substr(x, 1, 1) ~ /[[:punct:]]/) x = substr(x, 2) } while (x != c); return x }
function shape(v,   w, n, a, i, x, m, g, k) { w = v; gsub(/https?:\/\/[^ ]+/, "", w); if (w ~ /[`{}<>$\\=]/) return "code or a test (a backtick or one of { } < > $ \\ =): say it in product words"
  n = split(w, a, /[ \t]+/); for (i = 1; i <= n; i++) { x = a[i]; if (!index(x, "/")) continue; x = lead(x); sub(/[^A-Za-z0-9_\/-]+$/, "", x)
    if (x ~ /^(\.\.?|~)\//) return "a file path (a / outside a web address): give it in where: alone"
    m = split(x, g, "/"); for (k = 1; k <= m; k++) if (g[k] ~ /^[^\/]*\.[A-Za-z][A-Za-z0-9]*$/) return "a file path (a / outside a web address): give it in where: alone" }
  if (w ~ /(^|[ (])[a-z][a-z0-9_-]*\.[a-z][a-z0-9]*([ ,;:)]|$)/) return "a file name (a lowercase word.ext): give it in where: alone"
  if (w ~ /(^| )--?[A-Za-z]/) return "a runner command (a word starting - or --): say what was run in product words"; return "" }
BEGIN { n = split("kind stage about promise breaks-if saw where evidence proposal same-as hold", F, " "); split("“ ” ‘ ’ « »", q, " "); for (i in q) TQ[q[i]] = 1 }
NR == 1 { if ($0 != "vid: watch finding") BAD1 = 1; next }
{ k = $0; sub(/:.*/, "", k); if (index($0, ":") == 0) { X[++NX] = $0; next } v = substr($0, length(k) + 2); v = tr(v); K[++NK] = k; V[k] = v; HAS[k] = 1 }
END { if (BAD1) { print "✗ form — the first line is vid: watch finding"; bad = 1 }
  for (i = 1; i <= NX; i++) { print "✗ form — a line out of the form, not <field>: <words>: " X[i]; bad = 1 }
  j = 0; for (i = 1; i <= NK; i++) { k = K[i]; if (k == "ruling") { if (i != NK) OUT[k] = "ruling: is the last line, when given"; continue } ok = 0; for (m = 1; m <= n; m++) if (F[m] == k) ok = m
    if (!ok) { print "✗ " k " — not a field of the finding's form"; bad = 1; continue } if (ok <= j) OUT[k] = "out of the form's order: kind, stage, about, promise, breaks-if, saw, where, evidence, proposal, same-as, hold"; j = ok }
  kd = V["kind"]
  for (m = 1; m <= n; m++) { f = F[m]; v = V[f]; w = ""
    if (!(f in HAS)) w = "missing: every field of the form is a line, empty or not"; else if (f in OUT) w = OUT[f]
    else if (f == "kind" && v !~ /^(defect|gap|rule|decision|question|evidence)$/) w = "one of defect, gap, rule, decision, question, evidence"
    else if (f == "stage" && v !~ /^[0-9]+$/) w = "a stage's number"; else if (f == "about" && v == "") w = "the card ids, ROW or REQ ids or ticket the finding is about"
    else if (f == "hold" && v !~ /^(no|asked for stage [0-9]+)$/) w = "no, or asked for stage <N>"; else if (f == "same-as" && v !~ /^(none|watch #[0-9]+|[^ ]+)$/) w = "none, watch #<m>, or a key"
    else if (f == "evidence" && v != "" && v !~ /^(https:\/\/github\.com\/[^ \/]+\/[^ \/]+\/(issues|pull)\/[0-9]+#issuecomment-[0-9]+|watch #[0-9]+) (confirmed|refuted|inconclusive)$/) w = "a probe's link (its comment's address, or watch #<n>), then confirmed, refuted or inconclusive"
    else if (f != "where" && f != "evidence" && shape(v) != "") w = shape(v)
    else if (f == "evidence" && v == "" && (kd == "defect" || kd == "rule")) w = "a " kd " needs a probe's evidence"
    else if ((f == "promise" || f == "breaks-if") && v == "" && kd == "gap") w = "a gap says what it must do (promise:) and the harm (breaks-if:)"
    else if (f == "proposal" && v == "" && kd == "decision") w = "a decision finding gives the change proposed, in product words"
    if (w == "") print "✓ " f; else { print "✗ " f " — " w; bad = 1 } }
  if ("ruling" in HAS) { w = ""; if ("ruling" in OUT) w = OUT["ruling"]; else if (LOGIN != LEAD || LEAD == "") w = "only the board's team lead (" (LEAD == "" ? "none named" : LEAD) ") gives a ruling"; else if (kd != "evidence") w = "a ruling is given on kind evidence alone"; else if (shape(V["ruling"]) != "") w = shape(V["ruling"])
    if (w == "") print "✓ ruling"; else { print "✗ ruling — " w; bad = 1 } }
  exit bad }
AWK
}
CK=$(ckp)
chk() { awk -v LEAD="$(bline team-lead)" -v LOGIN="$LOGIN" "$CK" "$1"; }
CMD=${1:-}; [ $# -eq 0 ] || shift
case $CMD in
  refresh) fresh; echo "as of $(meta now)"; cat "$W/summary"; w=$(meta boardwhy); [ -z "$w" ] || echo "board unread — $w" ;;
  list) [ -f "$W/cards" ] || die 'no cards yet: run refresh first'; FA='' FG='' MO='' SG='' WH='' NW='' SZ='' AL=''
    while [ $# -gt 0 ]; do case $1 in --family) FA=$2; shift 2 ;; --flag) FG=$2; shift 2 ;; --module) MO=$2; shift 2 ;; --stage) SG=$2; shift 2 ;; --who) WH=$2; shift 2 ;; --new) NW=1; shift ;; --size) SZ=$2; shift 2 ;; --all) AL=1; shift ;; *) die "list: unknown option $1" ;; esac; done
    awk -F'\t' -v fa="$FA" -v fg="$FG" -v mo="$MO" -v sg="$SG" -v wh="$WH" -v nw="$NW" -v sz="$SZ" -v al="$AL" '$19 == 1 { next } !al && $20 != 1 { next } fa != "" && $2 != fa { next }
      fg != "" && index("," $14 ",", "," fg ",") == 0 && index("," $14 ",", "," fg "*,") == 0 { next } mo != "" && index(" " $26 " ", " " mo " ") == 0 { next } sg != "" && $25 != sg { next }
      wh != "" && index($4, wh) == 0 { next } nw && $23 != 1 { next } sz != "" && $17 != sz { next } { printf "%d. %s | %s | flags %s | %s | %s | %s | %s\n", ++n, $1, $2, $14, ($16 == "" ? "-" : $16), $17, $18, $3 }' "$W/cards" ;;
  card) [ $# -eq 1 ] || die 'usage: card <id>'; r=$(cardrow "$1") || die "no card $1"
    printf '%s\n' "$r" | awk -F'\t' '{ n = split("id family what who why when binds|held by|undo moved overlaps struggle checked", a, /[ |]/); split("1 2 3 4 5 6 7 8 9 10 11 12 13", c, " ")
      print "id: " $1; print "family: " $2; print "what: " $3; print "who: " $4; print "why: " $5; print "when: " $6; print "binds: " $7; print "held by: " $8; print "undo: " $9; print "moved: " $10; print "overlaps: " $11
      print "struggle: " $12; print "checked: " $13; print "flags: " $15; print "module: " ($16 == "" ? "none" : $16); print "size: " $17; print "checked state: " $18; print "decide: " ($28 == 1 ? "here" : "not here: " $29) }' ;;
  trace|reach) [ $# -eq 1 ] || die "usage: $CMD <card, commit, ROW, REQ, step or module>"; amode "$CMD" "$1" ;;
  check) [ $# -eq 1 ] && [ -f "$1" ] || die 'usage: check <file>'; [ -f "$RD/meta" ] || die 'nothing is read yet: run refresh first'; chk "$1" ;;
  post) K=${1:-}; [ $# -eq 0 ] || shift; [ -f "$W/cards" ] || die 'no cards yet: run refresh first'
    case $K in
      checked) IDS=''; V=''; NR=''; while [ $# -gt 0 ]; do case $1 in fine|doubt|raised) V=$1; shift; break ;; *) cardrow "$1" > /dev/null || die "refused — no card $1: nothing posted"; IDS="$IDS$1
"; shift ;; esac; done
        [ -n "$IDS" ] && [ -n "$V" ] || die 'usage: post checked <id>… fine|doubt|raised [#<n>] "<one line>"'
        if [ "$V" = raised ]; then case ${1:-} in '#'[0-9]*) NR=$1; shift ;; *) die 'refused — raised names the finding: raised #<n>; nothing posted' ;; esac; fi
        L=$*; [ -n "$L" ] || die 'refused — a check carries one line: nothing posted'; case $L in *'
'*) die 'refused — the check is one line: nothing posted' ;; esac
        S=$(stage); [ -n "$S" ] || die 'refused — the board names no stage now: nothing posted'; N=$(logno "$S"); [ -n "$N" ] || die 'the log could not be found or made'
        printf '%s' "$IDS" | awk -v v="$V${NR:+ $NR}" -v l="$L" 'NF { print "checked: " $0 " " v " — " l }' > "$W/post.body"
        ghw issue comment "$N" -R "$REPO" --body-file "$W/post.body" || die 'the check could not be posted'; echo "posted on the stage $S log #$N"; AGAIN=$N; again fresh ;;
      probe) [ $# -ge 2 ] && [ -f "$2" ] || die 'usage: post probe <id> <file> [--on #<n>]'; ID=$1; PF=$2; ON=''; [ "${3:-}" != --on ] || ON=${4#\#}; cardrow "$ID" > /dev/null || die "refused — no card $ID: nothing posted"
        K1=$(awk -F'\t' -v i="$ID" '{ split($6, a, "\036"); p = "vid: probe " i " attempt "; if (index(a[1], p) == 1) { k = substr(a[1], length(p) + 1) + 0; if (k > m) m = k } } END { print m + 1 }' "$RD/comments")
        W1=$(awk -v i="$ID" -v k="$K1" 'NR == 1 { if ($0 != "vid: probe " i " attempt " k) { print "the first line is vid: probe " i " attempt " k; exit } next }
          { L[++n] = $0 } END { if (NR == 0) { print "the file is empty"; exit } split("claim conditions refutes confirms control budget commit environment run", F, " "); j = 1
            for (i = 1; i <= n && j <= 9; i++) if (index(L[i], F[j] ":") == 1) j++; if (j <= 9) { print "no " F[j] ": line, in the order claim, conditions, refutes, confirms, control, budget, commit, environment, run"; exit }
            o = 0; c = 0; for (; i <= n; i++) if (L[i] ~ /^```/) { if (!o) o = i; else if (!c) c = i } if (!o || !c) { print "the script goes in a fenced block after run:"; exit }
            if (L[n] !~ /^observed: [^ ]+ (confirmed|refuted|inconclusive) — ./) { print "the last line is observed: <commit> confirmed|refuted|inconclusive — <summary>"; exit } if (n != c + 1) print "observed: is the line right after the fenced block" }' "$PF")
        [ -z "$W1" ] || die "refused — $W1: nothing posted"
        if [ -n "$ON" ]; then N=$ON; else S=$(stage); [ -n "$S" ] || die 'refused — the board names no stage now'; N=$(logno "$S"); fi
        ghw issue comment "$N" -R "$REPO" --body-file "$PF" || die 'the probe could not be posted'; echo "posted the probe of $ID, attempt $K1, on #$N"; AGAIN=$N; again fresh ;;
      finding) [ $# -eq 1 ] && [ -f "$1" ] || die 'usage: post finding <file>'; chk "$1" > "$W/check.out" || { cat "$W/check.out"; die 'refused — check marks a field: nothing opened'; }
        KD=$(sed -n 's/^kind: *//p' "$1" | head -n 1); TL=$(sed -n 's/^promise: *//p' "$1" | head -n 1); [ -n "$TL" ] || TL=$(sed -n 's/^saw: *//p' "$1" | head -n 1)
        U=$(ghw issue create -R "$REPO" --title "$KD: $(printf '%s' "$TL" | cut -c1-60)" --label "$(meta prefix)watch" --body-file "$1") || die 'the finding could not be opened'
        echo "opened $U"; rm -f "$W/form"; again fresh ;;
      decision) [ $# -eq 3 ] || die 'usage: post decision <ticket> "<what>" "<why>"'; T=${1#\#}; WH=$2; WY=$3
        [ "$(meta mode)" != manual ] || die "refused — the board says mode: manual: in GitHub manual the dev side is the team's own, and an engineer's decision goes nowhere: nothing posted"
        case "$WH$WY" in *'
'*) die 'refused — what and why are one line each: nothing posted' ;; esac; case $WH in *' | why:'*) die 'refused — the why goes in its own argument: nothing posted' ;; esac; [ -n "$WH" ] && [ -n "$WY" ] || die 'refused — a decision gives what and why'
        R=$(awk -F'\t' -v t="$T" '$1 == "ticket" && $2 == t { print $3 "\t" $5; exit }' "$RD/issues"); [ -n "$R" ] || die "refused — #$T is no ticket in the read: nothing posted"
        [ "${R%%	*}" = open ] || die "refused — #$T is not open: a decision goes on an open ticket alone; nothing posted"
        TOK=$(meta token); case ",${R#*	}," in *",$(meta prefix)dev-$TOK,"*) [ -n "$TOK" ] ;; *) false ;; esac || die "refused — #$T is not held by DevAgent $DEV (no $(meta prefix)dev-$TOK label): a decision goes on your own DevAgent's ticket alone; nothing posted"
        [ "$(meta engineer)" = "$LOGIN" ] || die "refused — $LOGIN is not DevAgent $DEV's engineer on the registry issue ($(meta engineer)): nothing posted"
        P=$(awk -F'\t' -v t="$T" '$1 == "pr" && $3 == "OPEN" { split($8, a, "\036"); x = a[1]; sub(/^ticket: #/, "", x); sub(/[^0-9].*/, "", x); if (x == t) p = $2 } END { print p }' "$RD/prs"); N=${P:-$T}
        KEY=$LOGIN-$(utc); k=1; KK=$KEY; while awk -F'\t' -v n="$N" -v k="$KK" '$1 == n { split($6, a, "\036"); if (a[1] == "EN: decision " k) f = 1 } END { exit !f }' "$RD/comments"; do k=$((k + 1)); KK=$KEY-$k; done
        printf 'EN: decision %s\n%s | why: %s\nby: %s\n' "$KK" "$WH" "$WY" "$LOGIN" > "$W/post.body"
        if [ -n "$P" ]; then ghw pr comment "$P" -R "$REPO" --body-file "$W/post.body"; else ghw issue comment "$T" -R "$REPO" --body-file "$W/post.body"; fi || die 'the decision could not be posted'
        echo "posted EN: decision $KK on #$N"; AGAIN=$N; again fresh ;;
      *) die 'usage: post checked|probe|finding|decision …' ;; esac ;;
  mark) [ $# -ge 3 ] || die 'usage: mark <id> flag 9|10|11 "<why>", or mark <id> size read|probe|real'; cardrow "$1" > /dev/null || die "no card $1"
    case $2 in flag) case $3 in 9|10|11) ;; *) die 'the agent marks flags 9, 10 and 11 alone' ;; esac; printf 'flag\t%s\t%s\t%s\n' "$1" "$3" "$(printf '%s' "${4:-}" | tr '\t\n' '  ')" >> "$W/readings" ;;
      size) case $3 in read|probe|real) ;; *) die 'a size is read, probe or real' ;; esac; printf 'size\t%s\t%s\n' "$1" "$3" >> "$W/readings" ;; *) die 'usage: mark <id> flag|size …' ;; esac
    echo "marked $1 ($2 $3), in this watch folder alone"; again built ;;
  unrecorded) [ $# -eq 2 ] || die 'usage: unrecorded <pull request> "<what>"'; printf 'un\t%s\t%s\t%s\n' "${1#\#}" "$(printf '%s' "$2" | tr '\t\n' '  ')" "$LOGIN" >> "$W/readings"; echo "kept the unrecorded decision on #${1#\#}, in this watch folder alone"; again built ;;
  form) [ $# -eq 2 ] && [ -f "$2" ] || die 'usage: form <id> <fields file>'; cardrow "$1" > /dev/null || die "no card $1"
    { echo 'vid: watch finding'; for f in kind stage about promise breaks-if saw where evidence proposal same-as hold; do printf '%s: %s\n' "$f" "$(sed -n "s/^$f:[[:space:]]*//p" "$2" | head -n 1)"; done; } > "$W/form.body"
    chk "$W/form.body" > "$W/form.marks" || true
    { printf 'id\t%s\n' "$1"; sed -n '2,$p' "$W/form.body" | awk '{ k = $0; sub(/:.*/, "", k); v = substr($0, length(k) + 2); sub(/^ /, "", v); print "field\t" k "\t" v }'
      awk '/^✓ / { x = $0; sub(/^✓ /, "", x); print "mark\t" x "\t1\t" } /^✗ / { x = $0; sub(/^✗ /, "", x); k = x; sub(/ — .*/, "", k); w = x; sub(/^[^ ]+ — /, "", w); print "mark\t" k "\t0\t" w }' "$W/form.marks"
      if ! sed -n '2,$p' "$W/form.body" | grep -qv ': *$'; then echo 'state	new'; elif grep -q '^✗' "$W/form.marks"; then echo 'state	drafted'; else echo 'state	checked'; fi; } > "$W/form"
    cat "$W/form.marks"; again built ;;
  views) views "$@" ;;
  *) die 'usage: refresh | views | list | card | trace | reach | check | post | mark | unrecorded | form (see the head of checks/watch.sh)' ;;
esac
