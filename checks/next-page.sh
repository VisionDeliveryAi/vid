#!/bin/sh
# Purpose: the owner's panel's list (FB-5 A1), .vid/face/list.json, the one file hooks/face draws in ticket mode, and its sections 5
# and on as text. Run at the top of ViD's repository, in both GitHub modes. It reads nothing from GitHub and writes nothing to it, or
# to the project's records: its sources are the sort as it stands (queue.sh sorted), the owner's backlog (.vid/decide/queue/backlog)
# and, in GitHub manual alone (lib.sh manual), the call's read (.vid/round/read, GM-4 F3), the read before it (.vid/round/read.prev,
# kept by the connect at the call's start), the log (.vid/tw/log), the plan's steps and the setup's teams as the planner reads them
# (planner.sh steps and teams, GM-4 F10), STAGES.md's release names, the accepted records (.vid/decide/accepted-at and merges, the
# landings' resets in rulings, the handed record's rows) and the call's lines (next.sh triggers), kept in .vid/next/lines. It judges
# and sorts nothing: what stands in sections 1 to 4 is queue.sh's, and it counts nothing the call's lines count. The asks of the call's
# lines (FP-P1 F-34 panel), in GitHub manual alone: each `context ask` line an entry of `asks` ({what, command}), each `context
# unit-ask` line one of `pieceAsks`; shown, never held: no queue item, no answer. GitHub auto writes both empty.
#   write [<lines file>]   the list, written whole by a rename; the lines .vid/next/lines by default, none kept is no lines; prints
#                      `list .vid/face/list.json`. No lock, no sync. A sort that cannot be read is refused, the list as it was; a
#                      plan that cannot be read keeps the plan and the teams last written, says so under the counts, exit 1.
#                      GitHub manual (PACE-TAB): `pace` on a line of its own before the plan's (pace_ below), only once a ticket is published.
#                      GitHub manual (FP-P1 F-45): beside the list, the team's copy .vid/face/team-plan.md by a rename and its
#                      page .vid/pages/team-plan.html (page.sh); a plan that cannot be read leaves both as they were.
#                      Call-cost part 6 (K20): a part of the call (lib.sh dpon): within a call, made and written at most once between
#                      two writes for one lines file (its content, the scripts' code and the VID_ variables the key), and not again while the files it
#                      wrote are as it wrote them; so the end's team-plan uses the sort's (the raise writes none in a call, queue.sh)
#   text [<lines file>]    GitHub manual: the plan and each team as text, a step a line
# The team's copy (FP-P1 F-45, GitHub manual alone): Markdown drawn in make's one pass from the values that fill the list's plan and
# teams, for the team (github.sh team-plan writes it to the branch vid-plan): a head (the title, a `Drawn at <time>.` line, the
# third), then the plan and each team in the panel's order, headings and labelled lines (`- who: <value>`), no table, so a value
# holding `|` stands as it is. Every field of the plan and the teams is there in its shown form, but a team's kind (it places the
# section) and the owner's alone, left out: a `Since your last call:` note and the release words of the sort (`plan.releases[].words`).
# ViD's own words in it never address the owner; values are written as they stand.
#   board                  (EW-4.7, ENGINEERS-WATCH) the watch board's body, printed, for github.sh board-sync; read only, in both modes
#   console                (BL-B5) ViD's console, GitHub auto alone (lib.sh ghmode is exactly auto; else refused in one line, nothing
#                      written): .vid/face/console.json, format 1, kind vid, written whole by a rename, from the records alone: title; repo,
#                      the code repository's name (LIVE-PANELS §4; the records' paths are written from the project's folder);
#                      board, this script's own board body parsed by the watch board's one parse (lib/board.awk, as watch.sh's), or
#                      null with boardWhy; findings, .vid/decide/queue.md as it stands with queue.html's path; replans, the
#                      plan-change events after the plan's first, newest first; stages, each stage's summary.md of its newest
#                      candidate (the one close.sh uses), newest stage first; completion, .vid/decide/completion.md with its outcome
#                      (.vid/decide/completion.outcome, unknown with none), and beside `met` alone where, queue.sh addresses' lines for
#                      the last closed stage; pace (PACE-TAB, pace_ below),
#                      only once a ticket is published; messages, the owner's list's own (tell.sh json), no
#                      such field while none was sent. Made whole at every call (the board's steps from the
#                      keyed plan cache, .vid/face/plan.cache), and written only when it differs from the file in place but for
#                      `written` (so the time of its last change) and the board's asOf. A write that fails keeps the old file and puts one line,
#                      `<time> <why>`, in .vid/console.failed (beside .vid/face, so a face folder that cannot be written still says
#                      it), removed at the next good write; exit 1 with `console failed — <why>`. Run at github.sh state-save's
#                      start and round.sh wait's, and by tell.sh once it wrote a line, in GitHub auto; it reads nothing from GitHub. BL2-1 D3.5: its devagents, each
#                      DevAgent lib.sh devagents lists, in its order, with its view as ViD last read it from GitHub
#                      (.vid/face/devagents/<token>.json, `-` for a DevAgent with no token), posted (the view's notes.saved) and read
#                      (when ViD last read GitHub for the views); with no view, file null and why: the failed read's line
#                      (.vid/face/devagents/why), else `DevAgent has posted nothing to GitHub yet` once a read stands, else `ViD has not
#                      read the DevAgents' views from GitHub yet`. Never a file of a DevAgent's or an engineer's folder
#                      Beside it, when it differs but for `written`, .vid/face/asked.json, for the pages of ViD's app alone (DELIVERY-PAGES-SPEC D5):
#                      format 1, written, and asked, an entry for each number of the owner's queue in its order: q, key, open, asked (when),
#                      title and ask as they stood when it was answered (.vid/decide/queue/titles, "" for none), words (ViD's), and once
#                      answered choice, answer, result, who (`You`, `ViD, in your place`, `A stand-in` or `ViD, by the spec`) and when; all
#                      five "" where no answer is recorded. A question an answer leaves open on purpose (a production yes declined; lib/board.awk
#                      staysopen) has them too, `open` still true; the board has it open, its ruling `waiting`, and does not count it as waiting
#   devagents              (BL2-1 D3.4) the DevAgents' views from GitHub, GitHub auto alone with a DevAgent registered (else refused in
#                      one line): .vid/face/devagents/watch-note.txt (`repo:`, the code repository), then watch.sh views --every 300
#                      run in that folder, which reads GitHub and posts nothing; prints its last line and exits with its exit. Started
#                      detached by round.sh wait, which records its pid and start (.vid/face/devagents/run) and stops its process group
#                      at its limit. It keeps, in that folder, ended (`<UTC> TAB <exit> TAB <its last line>`, at its end) and readat
#                      (`<seconds of the last whole read> TAB <UTC>`: the `as of` time of a read, or the time of a `views unchanged`
#                      that came after --every had passed, when the views' key was read), the read the console says
# The plan and the teams (GitHub manual's, as the plan page was). A step is on one card, in its lane's team and its release; a step
# of a lane no team holds, and a ticket of a step the plan no longer holds, each in a section of its own after the teams. Accepted:
# it has a ticket, each of its tickets has an acceptance recorded, and none of its tests was reset by a landing since; with no ticket,
# each of its tests is accepted on the handed record. Closed is not accepted. Else it is being built (pieces or an open pull request,
# or its ticket closed), taken (a `vid: claimed` comment or an assignee, as next.sh reads taken), sent with nobody on it, or not sent.
# A ticket not read at this call reads as the read before had it, else as taken, and its card says so. What a step builds on is
# the steps not accepted it builds on, directly or through others; its card names those no other of them builds on.
# A card's notes: blocked, the team's changes (the call's team-change moves), its tests reworded or retired (the call's counted
# lines), an open question, another ticket of the step, and what is new since the owner's last call: the two reads compared, a ticket
# sent, closed or taken, pieces given or done, pull requests opened or merged. A ticket a read could not read in part is left out of
# the comparison; with no read before, or one that failed whole (an `unread round` line and no `ticket` line), nothing is compared.
# serves: tickets
set -eu
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
T=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$T"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "next-page.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
TAB=$(printf '\t')
die() { echo "ViD next-page: $*" >&2; exit 2; }
ref() { echo "ViD next-page: refused — $*" >&2; exit 1; }
RD=.vid/round/read; PRV=.vid/round/read.prev; LOG=.vid/tw/log; QD=.vid/decide/queue; D=.vid/decide; LJ=.vid/face/list.json; PCA=.vid/face/plan.cache; PAC=.vid/face/pace.cache; VERB=${1:-}

# plan_: the planner's teams and steps in $T/pteams and $T/psteps, kept in .vid/face/plan.cache (`key <key>`, `T TAB <team line>`, `S TAB
# <step line>`, `end`) and read again only when the key changed: the cksum of what the two verbs read in GitHub manual, the plan
# block and RUN-STATE's mode: and stage:, the setup (.vid/tw/settings, .vid/plan/setup), the log and the stage each recorded writing names,
# the applied commit (its PRD.md, INVENTORY.md, STAGES.md, GRADING-CHECKLIST.md and ARCHITECTURE.md, never the working tree's), HEAD's PLAN.md, the
# budget, and the scripts themselves; BL-B5: in GitHub auto, where the planner reads the working tree and neither the log nor a recorded
# writing's stage, the working tree's PRD.md, INVENTORY.md, STAGES.md, PLAN.md, ARCHITECTURE.md and GRADING-CHECKLIST.md in their place. Only `write` and `console` keep it; a run that fails keeps
# nothing. pkey sets PK, the key; pheld: the cache in place is whole and of that key
pkey() { PK=$({ set +e; plan_block; grep -E '^(mode|stage):' .vid/RUN-STATE.md; for f in .vid/tw/settings .vid/plan/setup .vid/tw/log .vid/budget "$HERE/planner.sh" "$HERE/stages.sh" "$HERE/prd.sh" "$HERE/lib.sh"; do
      [ "$f" != .vid/tw/log ] || manual || continue; echo "== $f"; cat "$f"; done
    if manual; then grep -H '^- stage: ' .vid/tw/out/issue-*.md; fi; _c=$(applied); git rev-parse "${_c:-none}^{commit}"; git rev-parse HEAD:./PLAN.md
    manual || for f in PRD.md INVENTORY.md STAGES.md PLAN.md ARCHITECTURE.md GRADING-CHECKLIST.md; do echo "== working $f"; cat "$f"; done; } 2>/dev/null | cksum | tr ' ' '-'); }
pheld() { [ -f "$PCA" ] && [ "$(sed -n 1p "$PCA")" = "key $PK" ] && [ "$(tail -n 1 "$PCA")" = end ]; }
plan_() { pkey; if pheld; then sed -n 's/^T	//p' "$PCA" > "$T/pteams"; sed -n 's/^S	//p' "$PCA" > "$T/psteps"; return 0; fi
  lread "$T/pteams" planner teams && lread "$T/psteps" planner steps || return 1
  case $VERB in write|console) mkdir -p .vid/face && { echo "key $PK"; sed 's/^/T	/' "$T/pteams"; sed 's/^/S	/' "$T/psteps"; echo end; } | put "$PCA" || : ;; esac; }
# BL-B5: bsteps, the board's steps into $T/bs: under console through plan_ (its cache kept up to date); else from the cache when its key holds,
# and from the planner when it does not, keeping nothing (as before)
bsteps() { if [ "$VERB" = console ]; then plan_ || return 1; cp "$T/psteps" "$T/bs"; return 0; fi
  pkey; if pheld; then sed -n 's/^S	//p' "$PCA" > "$T/bs"; return 0; fi; lread "$T/bs" planner steps; }

# pace_ <steps|none>: PACE-TAB: $T/pace, the one line `"pace":{…},` of the panel's Progress tab (lib/pace.awk: the plan's tests accepted by the end
# of each day), empty when there is none: no ticket published, or the program failed, which stops nothing. <steps>, the plan's as planner.sh
# steps gives them. Kept in .vid/face/pace.cache (`key <key>`, the line, `end`) and worked out again only when the key changed: the checksum
# of the program and all it reads, the log's published lines and the four kinds of event picked out, so no other line of the two runs it, and
# the plans kept by their names, each its content's hash, and sizes. With `none`, the plan not read, the line kept last, "old":1 in it
pace_() { : > "$T/pace"; grep -hE '^(published|plan-change|stage-paid|accepted-outside|close-failing) ' "$LOG" .vid/metrics-events > "$T/pi" 2>/dev/null || :
  IFS= read -r _pl < "$T/pi" || return 0; case $_pl in 'published '*) ;; *) return 0 ;; esac   # the log's lines come first
  _pk=''; _pl=''; _pe=''; [ ! -f "$PAC" ] || { IFS= read -r _pk && IFS= read -r _pl && IFS= read -r _pe; } < "$PAC" || :
  case "$_pe $_pl" in 'end "pace":{'*'}') ;; *) _pk=''; _pl='' ;; esac
  if [ "$1" = none ]; then [ -z "$_pl" ] || _pl="\"pace\":{\"old\":1,${_pl#*\{}"
  else _pn="key $({ echo "$RNG"; cat "$HERE/lib/pace.awk" "$T/pi" "$1"; wc -c .vid/plans/*.plan
      cksum .vid/tw/handed .vid/tw/to-place "$D/log" "$D/rulings" "$D/merges" "$D/accepted-at" "$D/pr-asks"; } 2>/dev/null | cksum)"
    if [ "$_pk" != "$_pn" ]; then
      _pl=$(PACE_LOG="$T/pi" PACE_EV="$T/pi" PACE_ST="$1" awk "$RNG
$(cat "$HERE/lib/pace.awk")" < /dev/null 2>/dev/null) || _pl=''
      case $_pl in '"pace":{'*'}') { mkdir -p .vid/face && printf '%s\n%s\nend\n' "$_pn" "$_pl" | put "$PAC"; } 2>/dev/null || : ;; *) _pl='' ;; esac; fi; fi
  [ -z "$_pl" ] || printf '%s,\n' "$_pl" > "$T/pace"; }

# inputs <lines file>: every source as tagged lines into $T/f, read by the one awk program below; NOP when the plan could not be read
inputs() { NOP=''
  title=$({ git show HEAD:PRD.md 2>/dev/null || cat PRD.md 2>/dev/null || true; } | sed -n '1s/^# //p' | sed 's/[[:space:]]*—[[:space:]]*PRD[[:space:]]*$//')
  { printf 'CFG\ttitle\t%s\nCFG\tnowt\t%s\n' "${title:-ViD project}" "$(now)"; sed 's/^/S	/' "$T/sorted"
    [ ! -f "$QD/backlog" ] || awk -F'\t' '$3 != "done" { print "B\t" $1 "\t" $5 }' "$QD/backlog"; } > "$T/f"
  manual || { echo 'CFG	auto	1' >> "$T/f"; return 0; }
  if plan_; then :; else NOP=1; : > "$T/pteams"; : > "$T/psteps"; echo 'CFG	noplan	1' >> "$T/f"; fi
  { awk -F'\t' 'NF >= 4 { print "TEAM\t" $1 "\t" $4 "\t" $2 }' "$T/pteams"
    awk -F'\t' '{ print "ST\t" $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $9 }' "$T/psteps"
    [ ! -f "$1" ] || sed 's/^/X	/' "$1"
    [ ! -f "$RD" ] || sed 's/^/C	/' "$RD"
    if [ -f "$PRV" ]; then echo PREV; sed 's/^/P	/' "$PRV"; fi
    { cat "$LOG" 2>/dev/null || true; } | awk 'function kv(k,   i) { for (i = 3; i <= NF; i++) if (index($i, k "=") == 1) return substr($i, length(k) + 2); return "" }
      $1 == "withdrawn" { W[$2] = 1 } ($1 == "published" || $1 == "amended") && $2 ~ /^[0-9]+$/ { if (!($2 in S)) { O[++n] = $2; A[$2] = kv("at") } if ($1 == "published") delete W[$2]; S[$2] = kv("step"); if (kv("kind") != "") K[$2] = kv("kind"); r = kv("rows"); gsub(/,/, " ", r); R[$2] = (r == "-" ? "" : r) }
      END { for (i = 1; i <= n; i++) if (!(O[i] in W)) print "PUB\t" O[i] "\t" (S[O[i]] == "" ? "-" : S[O[i]]) "\t" R[O[i]] "\t" K[O[i]] "\t" A[O[i]] }'
    { awk '/^```vid-stages/ { b = 1; next } b && /^```/ { exit } b' STAGES.md 2>/dev/null || true; } |
      awk -F'|' '$1 ~ /^STAGE-[0-9]+[ \t]*$/ { s = $1; sub(/^STAGE-/, "", s); gsub(/[ \t]/, "", s); n = $2; gsub(/^[ \t]+|[ \t]+$/, "", n); print "SN\t" (s + 0) "\t" n }'
    { cat "$D/accepted-at" 2>/dev/null || true; } | awk 'NF >= 2 { print "AC\t" $2 }'
    { cat "$D/merges" 2>/dev/null || true; } | awk -F'\t' '$2 != "" { print "AC\t" $2 }'
    { cat "$D/rulings" 2>/dev/null || true; } | awk -F'\t' 'NF >= 3 { print "RU\t" $2 "\t" $3 }'
    { cat .vid/tw/handed 2>/dev/null || true; } | awk '$1 == "row" { print "HS\t" $2 "\t" $3 }'
    if [ -f "$QD/ids" ] && [ -f "$QD/items" ]; then awk -F'\t' '$1 ~ /^question:[0-9]+:/ { split($1, a, ":"); print "QU\t" a[2] }' "$QD/items"; fi; } >> "$T/f"
  for r in "$RD" "$PRV"; do [ ! -f "$r" ] || awk -F'\t' '$1 == "ticket" { print $2 "\t" $5 }' "$r"; done | sort -u | while IFS="$TAB" read -r n c; do
    printf 'TE\t%s\t%s\n' "$n" "$(epoch "$c")"; done >> "$T/f"
  awk -F'\t' '$1 == "PUB" && $6 != "" { print $2 "\t" $6 }' "$T/f" | while IFS="$TAB" read -r n c; do printf 'PE\t%s\t%s\n' "$n" "$(epoch "$c")"; done > "$T/pe"; cat "$T/pe" >> "$T/f"
  printf 'CFG\trepo\t%s\nCFG\tpx\t%s\nCFG\tnow\t%s\n' "$(skey repo)" "$(skey labels-prefix)" "$(date -u +%s)" >> "$T/f"; }

# make <lines file>: $T/head (the sort's part of the list, one line), $T/board (the plan, then the teams, a line each), $T/text
# and, in GitHub manual with the plan read, $T/tp (the team's copy)
make() {
  [ -f .vid/tw/settings ] || ref 'this is no ticket-mode project: there is no .vid/tw/settings here'
  if ! sh "$HERE/queue.sh" sorted > "$T/sorted" 2> "$T/err"; then sed 's/^/    /' "$T/err" >&2; ref 'the sort could not be read (queue.sh sorted); the list is as it was'; fi
  inputs "$1"; : > "$T/text"; rm -f "$T/tp"
  awk -F'\t' -v HD="$T/head" -v BD="$T/board" -v TX="$T/text" -v TP="$T/tp" "$BLKL"'
    function js(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/\t/, " ", s); gsub(/[\001-\037]/, "", s); return "\"" s "\"" }
    # FP-P1 F-45, the team copy: mdv a value as it stands (no tab, no control character), mdl a labelled line added, mdb a heading
    # and its lines, mdk a link (its words alone with no address), mdc a card
    function mdv(s) { gsub(/\t/, " ", s); gsub(/[\001-\037]/, "", s); return s }
    function mdl(f, k, v) { return f (f == "" ? "" : "\n") "- " k ": " v }
    function mdb(h, f) { print "\n" h (f == "" ? "" : "\n\n" f) > TP }
    function mdk(w, u) { return u == "" ? w : "[" w "](" u ")" }
    function mdc(s,   f, i, x, u, a) {
      f = ""; if (FLAG[s] != "") f = mdl(f, "flag", FLAG[s]); f = mdl(f, "state", SAY[ST[s]])
      f = mdl(f, "ticket", MAIN[s] == "" ? "none" : mdk("#" MAIN[s], REPO == "" ? "" : "https://github.com/" REPO "/issues/" MAIN[s]))
      f = mdl(f, "pieces", DN[s] " of " PC[s] " done"); if (WHO[s] != "") f = mdl(f, "who", mdv(WHO[s]))
      f = mdl(mdl(f, "pull requests ready", RDY[s]), "pull requests in draft", DRF[s])
      x = ""; for (i = 1; i <= NPL[s]; i++) x = x (i > 1 ? ", " : "") mdk("#" PLN[s, i], REPO == "" ? "" : "https://github.com/" REPO "/pull/" PLN[s, i]) (PLD[s, i] ? " draft" : "")
      f = mdl(f, "pull requests", x == "" ? "none" : x)
      if (day(WHEN[s]) != "") f = mdl(f, "sent", day(WHEN[s])); f = mdl(f, "days since sent", DAYS[s])
      x = ""; for (i = 1; i <= NON[s]; i++) x = x (i > 1 ? "; " : "") mdv(SNM[ON[s, i]]); f = mdl(f, "builds on", x == "" ? "nothing that is not accepted" : x)
      f = mdl(f, "holds up", pl(HU[s] + 0, "later step"))
      u = split(TIDS[s], a, " "); x = ""; for (i = 1; i <= u; i++) x = x (i > 1 ? " " : ": ") a[i]; f = mdl(f, "tests", NT[s] + 0 x)
      for (i = 1; i <= NN[s]; i++) if (index(NOTE[s, i], "Since your last call:") != 1) f = mdl(f, "note", mdv(NOTE[s, i]))
      mdb("**" mdv(SID[s]) " · " mdv(SNM[s]) "**", f) }
    function pl(n, w) { return n " " w (n == 1 ? "" : "s") }
    function add(a, x) { return a == "" ? x : a "," x }
    function list(a, n,   i, s) { s = ""; for (i = 1; i <= n; i++) s = s (i == 1 ? "" : i == n ? " and " : ", ") a[i]; return s }
    function nm(l) { return (l in NAME) ? NAME[l] : l }
    function gs(s,   g) { g = STG[s]; return g ~ /^[0-9]+$/ ? g + 0 : -1 }
    function gn(g) { return g < 0 ? "In no release" : SNAME[g] }
    function rname(g) { return g < 0 ? "In no release" : "Release " g (SNAME[g] == "" ? "" : " · " SNAME[g]) }
    function flag(i,   c) { c = "abcdefghijklmnopqrstuvwxyz"; return (i > 26 ? substr(c, int((i - 1) / 26), 1) : "") substr(c, (i - 1) % 26 + 1, 1) }
    function day(t,   m) { if (t !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/) return ""; m = substr("JanFebMarAprMayJunJulAugSepOctNovDec", (substr(t, 6, 2) - 1) * 3 + 1, 3)
      return (substr(t, 9, 2) + 0) " " m (substr(t, 1, 4) == substr(NOWT, 1, 4) ? "" : " " substr(t, 1, 4)) }
    # tk <read> <n>: the published ticket n names: n itself, or the ticket whose piece it is
    function tk(r, n) { return (n in ISPUB) ? n : ((r, n) in C2T) ? C2T[r, n] : (("C", n) in C2T) ? C2T["C", n] : (("P", n) in C2T) ? C2T["P", n] : "" }
    function taken(r, n) { return index("\001" IH[r, n] "\001", "\001vid: claimed") || (TA[r, n] != "" && TA[r, n] != "-") || UT[r, n] + 0 > 0 }
    function names(r, n, id,   i, m, w, j) { for (i = 1; i <= NB[r, n]; i++) { m = split(BL[r, n, i], w, /[^A-Za-z0-9_-]+/); for (j = 1; j <= m; j++) if (w[j] == id) return 1 } return 0 }
    function note(s, t) { NOTE[s, ++NN[s]] = t }
    function person(s, l,   a, m, i) { if (l == "" || l == "-") return; m = split(l, a, ","); for (i = 1; i <= m; i++) if (a[i] != "" && a[i] != "-" && !((s, nm(a[i])) in WS)) { WS[s, nm(a[i])] = 1; WP[s, ++NW[s]] = nm(a[i]) } }
    function ok(x) { return x ~ /^(accepted|accepted-by-ruling|owed|paid|held|known-limit)$/ }
    # step_ <s>: one step, or a ticket of no step (s its key), from its tickets: its state, its pieces, its people, its notes
    function step_(s,   m, a, i, j, n, r, u, c, acc, all, cl, opn, tkn, mt, w, x, k, q) {
      m = split(STK[s], a, " "); all = (m > 0); MAIN[s] = ""; split("", SEEN)
      for (i = 1; i <= m; i++) { n = a[i]; acc = (n in AC); x = 0; k = split(TR[n], w, " ")
        for (j = 1; j <= k; j++) { if (RUL[w[j]] == "reset" && !ok(HS[w[j]])) x++; if (!(w[j] in SEEN)) { SEEN[w[j]] = 1; TIDS[s] = TIDS[s] (TIDS[s] == "" ? "" : " ") w[j]; NT[s]++ } }
        if (acc && x) { acc = 0; note(s, pl(x, "test") " changed after " (TK[n] ~ /^(step|skeleton)$/ ? "the step" : "#" n) " was accepted") }
        if (!acc) all = 0
        # the ticket it is named by: the newest of its own kind not closed, else the newest
        mt = (TK[n] ~ /^(step|skeleton)$/) * 4 + (TST["C", n] != "CLOSED") * 2
        if (MAIN[s] == "" || mt >= BEST) { MAIN[s] = n; BEST = mt } }
      if (!m) { TIDS[s] = SR[s]; NT[s] = split(SR[s], w, " "); all = (NT[s] > 0); for (j = 1; j <= NT[s]; j++) if (HS[w[j]] !~ /^(accepted|accepted-by-ruling|paid)$/) all = 0 }
      opn = 0; tkn = 0; cl = (m > 0); PC[s] = 0; DN[s] = 0; NPL[s] = 0; RDY[s] = 0; DRF[s] = 0; NW[s] = 0; x = 0
      for (i = 1; i <= m; i++) { n = a[i]; r = HAS["C", n] ? "C" : HAS["P", n] ? "P" : ""
        if (r != "C") note(s, "#" n " was not read at this call" (r == "P" ? ": it is as the call before read it" : ""))
        if (r == "") { tkn = 1; cl = 0; continue }
        if (TST[r, n] != "CLOSED") cl = 0
        if (taken(r, n)) tkn = 1
        if (blkl(IL[r, n], PX) != "" && TST[r, n] != "CLOSED") { BLK[s] = 1; note(s, "The team marked #" n " blocked") }
        person(s, TA[r, n]); u = UT[r, n] + 0; PC[s] += u
        for (j = 1; j <= u; j++) { c = SK[r, n, j]; if (SS[r, n, c] == "CLOSED") DN[s]++; else person(s, SA[r, n, c]) } }
      for (j = 1; j <= NOP_["C"]; j++) { k = OPO["C", j]; q = tk("C", OP["C", k]); if (q == "" || SOF[q] != s) continue
        NPL[s]++; PLN[s, NPL[s]] = k; PLD[s, NPL[s]] = OD["C", k]; if (OD["C", k]) DRF[s]++; else RDY[s]++; person(s, OA["C", k]) }
      for (i = 1; i <= m && !NW[s]; i++) for (j = 1; j <= UT["C", a[i]]; j++) person(s, SA["C", a[i], SK["C", a[i], j]])
      ST[s] = all ? "accepted" : !m ? "unsent" : (PC[s] || NPL[s] || cl) ? "building" : tkn ? "taken" : "nobody"
      FILL[s] = all ? 100 : PC[s] ? int(DN[s] * 100 / PC[s]) : 0
      n = MAIN[s]; WHEN[s] = (n == "") ? "" : HAS["C", n] ? TCR["C", n] : HAS["P", n] ? TCR["P", n] : TAT[n]; x = (n in TE) ? TE[n] : PE[n]
      DAYS[s] = (x + 0 > 0 && NOW + 0 > x) ? int((NOW - x) / 86400) : 0
      for (j = 1; j <= NW[s]; j++) w[j] = WP[s, j]; WHO[s] = list(w, NW[s])
      if (cl && !all) note(s, "Its ticket is closed; it is not accepted yet")
      split("", w); for (i = 1; i <= m; i++) { n = a[i]; w["+"] += TADD[n]; w["-"] += TDROP[n]; w["q"] += QN[n] }
      if (w["+"]) note(s, pl(w["+"], "test") " added by the team")
      if (w["-"]) note(s, pl(w["-"], "test") " dropped by the team")
      if (m) { k = split(TIDS[s], q_, " "); x = 0; c = 0; for (j = 1; j <= k; j++) { if (CTD["restated", q_[j]]) x++; if (CTD["retired", q_[j]]) c++ }
        if (x) note(s, x " of its tests " (x == 1 ? "was" : "were") " reworded; its ticket holds the older words")
        if (c) note(s, c " of its tests " (c == 1 ? "is" : "are") " retired; its ticket still holds " (c == 1 ? "it" : "them")) }
      if (w["q"]) note(s, pl(w["q"], "question") " of the team " (w["q"] == 1 ? "waits" : "wait") " for an answer")
      for (i = 1; i <= m; i++) if (a[i] != MAIN[s]) note(s, "Also #" a[i] (TK[a[i]] == "" || TK[a[i]] == "step" ? "" : ", a " TK[a[i]] " ticket") (!HAS["C", a[i]] ? "" : TST["C", a[i]] == "CLOSED" ? ", closed" : ", open"))
      x = ""; for (i = 1; i <= m; i++) if (NEWS[a[i]] != "") x = x (x == "" ? "" : ", ") NEWS[a[i]]
      if (x != "") note(s, "Since your last call: " x) }
    function card(s,   i, b, u) {
      b = "{\"id\":" js(SID[s]) ",\"name\":" js(SNM[s]) ",\"flag\":" js(FLAG[s]) ",\"state\":" js(ST[s]) ",\"ticket\":" (MAIN[s] + 0) ",\"url\":" js(MAIN[s] == "" || REPO == "" ? "" : "https://github.com/" REPO "/issues/" MAIN[s]) ",\"done\":" DN[s] ",\"pieces\":" PC[s] ",\"who\":" js(WHO[s]) ",\"ready\":" RDY[s] ",\"drafts\":" DRF[s] ",\"pulls\":["
      for (i = 1; i <= NPL[s]; i++) b = b (i > 1 ? "," : "") "{\"n\":" PLN[s, i] ",\"url\":" js(REPO == "" ? "" : "https://github.com/" REPO "/pull/" PLN[s, i]) ",\"draft\":" (PLD[s, i] ? "true" : "false") "}"
      b = b "],\"sent\":" js(day(WHEN[s])) ",\"days\":" DAYS[s] ",\"buildsOn\":["; for (i = 1; i <= NON[s]; i++) b = b (i > 1 ? "," : "") js(SNM[ON[s, i]])
      b = b "],\"holdsUp\":" HU[s] + 0 ",\"tests\":" NT[s] + 0 ",\"testIds\":["; u = split(TIDS[s], c_, " "); for (i = 1; i <= u; i++) b = b (i > 1 ? "," : "") js(c_[i])
      b = b "],\"notes\":["; for (i = 1; i <= NN[s]; i++) b = b (i > 1 ? "," : "") js(NOTE[s, i])
      return b "]}" }
    function tline(s,   t, i) { t = SID[s] " · " SNM[s] " · " SAY[ST[s]] (MAIN[s] == "" ? "" : " · #" MAIN[s]) (PC[s] ? " · " DN[s] " of " pl(PC[s], "piece") " done" : "") (WHO[s] == "" ? "" : " · " WHO[s])
      if (NPL[s]) { t = t " · pull requests " RDY[s] " ready, " pl(DRF[s], "draft") ":"; for (i = 1; i <= NPL[s]; i++) t = t " #" PLN[s, i] }
      if (day(WHEN[s]) != "") t = t " · sent " day(WHEN[s]) ", " pl(DAYS[s], "day") " ago"
      if (ST[s] != "accepted" && (s in INPLAN)) { t = t " · builds on "; for (i = 1; i <= NON[s]; i++) t = t (i > 1 ? "; " : "") SNM[ON[s, i]]; if (!NON[s]) t = t "nothing that is not accepted" }
      if (HU[s]) t = t " · holds up " pl(HU[s], "later step")
      t = t " · " pl(NT[s] + 0, "test"); for (i = 1; i <= NN[s]; i++) t = t " · " NOTE[s, i]
      print t > TX }
    # tally <array of states> <n>: "3 steps: 1 accepted, 2 being built"
    function tally(a, n,   i, c, s) { for (i = 1; i <= n; i++) c[ST[a[i]]]++; s = ""
      for (i = 1; i <= 5; i++) if (c[SO_[i]]) s = s (s == "" ? "" : ", ") c[SO_[i]] " " SW[SO_[i]]
      return pl(n, "step") (s == "" ? "" : ": " s) }
    function who_(g, st,   i, j, n, w, h) { n = 0; for (i = 1; i <= ns; i++) if (gs(SO[i]) == g && ST[SO[i]] == st) for (j = 1; j <= NW[SO[i]]; j++) if (!(WP[SO[i], j] in h)) { h[WP[SO[i], j]] = 1; w[++n] = WP[SO[i], j] } return list(w, n) }
    $1 == "S" { l = $0; sub(/^S\t/, "", l); if (l == "") next; k = l; sub(/ .*/, "", k); v = (index(l, " ") ? substr(l, index(l, " ") + 1) : "")
      if (k == "sorted") SAT = v; else if (k == "state") STATE = v; else if (k == "unsorted") { if (!(v in UNS)) nun++; UNS[v] = 1 }
      else if (k == "release") { x = v; sub(/ .*/, "", x); RW[x + 0] = substr(v, length(x) + 2) } else if (k == "name") { x = v; sub(/ .*/, "", x); NAME[x] = substr(v, length(x) + 2) }
      else if (k == "line") { split(v, a, " "); L = ++nl; LK[L] = a[1]; LN[L] = a[2]; LI[L] = (a[3] == "-" ? "" : a[3]); cur = L; m = split(LI[L], b, ","); for (i = 1; i <= m; i++) if (!(b[i] in AT)) AT[b[i]] = (a[1] == "todo" ? a[2] : a[1] == "waiting" ? "Waiting" : a[1] == "changed" ? "Changed" : a[1] == "plan" ? "The plan" : "The rest") }
      else if (k == "ask") { AQ[cur, ++NA[cur]] = v }
      else if (k == "about") AB[cur, NA[cur]] = v
      else if (k == "message") AM[cur, NA[cur]] = v
      else if (k == "choice") ACH[cur, NA[cur], ++NC[cur, NA[cur]]] = v
      else if (k == "choose") { x = v; sub(/ .*/, "", x); AP[cur, NA[cur]] = x + 0; AW[cur, NA[cur]] = (index(v, " ") ? substr(v, index(v, " ") + 1) : "") }
      else V[cur, k] = v
      next }
    $1 == "B" { if ($2 in HELD) next; HELD[$2] = 1; HO[++nh] = $2; HW[$2] = $3; next }
    $1 == "CFG" { if ($2 == "repo") REPO = $3; else if ($2 == "px") PX = $3; else if ($2 == "now") NOW = $3; else if ($2 == "nowt") NOWT = $3; else if ($2 == "title") TITLE = $3; else if ($2 == "auto") AUTO = 1; else if ($2 == "noplan") NOPLAN = 1; next }
    $1 == "PUB" { TO[++nt] = $2; TS_[$2] = $3; TR[$2] = $4; TK[$2] = $5; TAT[$2] = $6; ISPUB[$2] = 1; next }
    $1 == "ST" { s = $2; SO[++ns] = s; SID[s] = s; SNM[s] = $3; STG[s] = $4; SR[s] = $5; gsub(/,/, " ", $6); SB[s] = $6; SL[s] = $7; INPLAN[s] = 1; next }
    $1 == "TEAM" { TM[++ntm] = $2; TAR[$2] = $4; NL[$2] = $3; for (i = 1; i <= $3; i++) { l = ($3 == 1 ? $2 : $2 "-" i); LT[l] = $2; LS[$2, i] = l } nlan += $3; next }
    $1 == "SN" { SNAME[$2] = $3; next }
    $1 == "AC" { AC[$2] = 1; next }
    $1 == "RU" { RUL[$2] = $3; next }
    $1 == "HS" { HS[$2] = $3; next }
    $1 == "QU" { QN0[$2]++; next }
    $1 == "TE" { TE[$2] = $3; next }
    $1 == "PE" { PE[$2] = $3; next }
    $1 == "PREV" { PREV = 1; next }
    $1 == "X" { t = $2
      if (t == "count") { if (!($3 in CNT)) CK[++ncnt] = $3; CNT[$3] = $4 }
      else if (t == "counted") CTD[$3, $4] = 1
      else if (t == "unread") UX[++nux] = $3 ($4 == "" || $4 == "-" ? "" : " " $4) ": " $5
      else if (t == "context" && $3 == "report") RPX[++nrp] = $5   # FB-3 A2
      # FP-P1 F-34 panel: the asks the call printed, shown and never held (no item, no answer)
      else if (t == "context" && $3 == "ask") { x = $4; sub(/^#/, "", x); ASKW[++nask] = "Ticket #" x " asks ViD to decide whether its work is done, at commit " $5 "."; ASKC[nask] = $6 }
      else if (t == "context" && $3 == "unit-ask") { x = $4; sub(/^#/, "", x); PASK[++npask] = "Pull request #" x " asks for a decision at " $6 ": " $7 }
      else if (t == "tiers") { for (i = 3; i <= NF; i++) { split($i, kv, "="); TIER[kv[1]] = kv[2] } }
      else if (t == "move" && $3 == "team-change") { s = $4; sub(/^#/, "", s); split(s, a, " "); TC[++ntc] = a[1] SUBSEP a[2] }
      else if (t == "quiet" && $4 == "team-dropped" && $7 == "declined") { s = $5; sub(/^#/, "", s); split(s, a, " "); TDC[a[1], a[2]] = 1 }   # SP-F75: a drop the owner declined is said no more
      next }
    $1 == "C" || $1 == "P" { r = $1; t = $2
      if (t == "ticket") { HAS[r, $3] = 1; if (r == "P") PT = 1; TST[r, $3] = $4; TA[r, $3] = $5; TCR[r, $3] = $6 }
      else if (t == "body") { NB[r, $3]++; BL[r, $3, NB[r, $3]] = substr($0, length($1 $2 $3) + 4) }
      else if (t == "sub") { if (!((r, $3, $5) in SS)) { UT[r, $3]++; SK[r, $3, UT[r, $3]] = $5 } SS[r, $3, $5] = $6; SA[r, $3, $5] = $7; C2T[r, $5] = $3 }
      else if (t == "issue") { IL[r, $3] = "," $4 ","; IH[r, $3] = $5 }
      else if (t == "open") { OP[r, $3] = $4; OPO[r, ++NOP_[r]] = $3; OD[r, $3] = ($6 == "true"); OA[r, $3] = $12 }   # C2: its author, the last column
      else if (t == "merged") { MG[r, $3] = $4; MGO[r, ++NMG[r]] = $3 }
      else if (t == "unread") { UNL[r, ++NUN[r]] = $3 SUBSEP $4 SUBSEP $5; if ($3 == "round") RB[r] = 1 }
      next }
    END {
      split("accepted building taken nobody unsent", SO_, " "); SW["accepted"] = "accepted"; SW["building"] = "being built"; SW["taken"] = "taken"; SW["nobody"] = "nobody has"; SW["unsent"] = "not sent yet"
      SAY["accepted"] = "Accepted"; SAY["building"] = "Being built"; SAY["taken"] = "Taken"; SAY["nobody"] = "Nobody has it"; SAY["unsent"] = "Not sent yet"
      # ---- the plan and the teams -------------------------------------------------------------------------------------------
      plan = "{\"releases\":[],\"hold\":{\"open\":0,\"others\":0,\"built\":0,\"rows\":[]}}"; teams = "[]"
      if (!AUTO && !NOPLAN) {
        # with exactly one lane, a step naming none is that lane'"'"'s, as the planner reads it
        if (nlan == 1) for (i = 1; i <= ns; i++) if (SL[SO[i]] == "-" || SL[SO[i]] == "") SL[SO[i]] = LS[TM[1], 1]
        if (PREV && RB["P"] && !PT) PREV = 0
        for (q in QN0) { n = tk("C", q); if (n != "") QN[n] += QN0[q] }
        for (i = 1; i <= ntc; i++) { split(TC[i], a, SUBSEP); if (names("C", a[1], a[2])) TADD[a[1]]++; else if (!((a[1], a[2]) in TDC)) TDROP[a[1]]++ }
        # what is new since the last call: a ticket left out of the comparison is one a read holds an unread line of, or of its piece
        for (k = 1; k <= 2; k++) { r = (k == 1 ? "C" : "P"); for (i = 1; i <= NUN[r]; i++) { split(UNL[r, i], a, SUBSEP); if (a[2] == "-") continue; n = tk(r, a[2]); if (n != "") BAD[n] = 1 } }
        if (PREV) for (i = 1; i <= nt; i++) { n = TO[i]; if (!HAS["C", n] || (n in BAD)) continue; x = ""
          if (!HAS["P", n] || (TST["P", n] == "CLOSED" && TST["C", n] == "OPEN")) x = add(x, "opened")
          else if (TST["P", n] == "OPEN" && TST["C", n] == "CLOSED") x = add(x, "closed")
          if (!RB["C"] && !RB["P"] && taken("C", n) && !(HAS["P", n] && taken("P", n))) x = add(x, "taken")
          g = 0; c = 0; for (j = 1; j <= UT["C", n]; j++) { k = SK["C", n, j]; if (!(("P", n, k) in SS)) g++; if (SS["C", n, k] == "CLOSED" && SS["P", n, k] != "CLOSED") c++ }
          if (g) x = add(x, pl(g, "piece") " given"); if (c) x = add(x, pl(c, "piece") " done")
          if (!RB["C"] && !RB["P"]) {
            for (j = 1; j <= NOP_["C"]; j++) { p = OPO["C", j]; if (tk("C", OP["C", p]) == n && !(("P", p) in OP) && !(("P", p) in MG)) x = add(x, "pull request #" p " opened") }
            for (j = 1; j <= NMG["C"]; j++) { p = MGO["C", j]; if (tk("C", MG["C", p]) == n && !(("P", p) in MG)) x = add(x, "pull request #" p " merged") } }
          gsub(/,/, ", ", x); NEWS[n] = x }
        # the steps, then the tickets of a step the plan no longer holds, each by a key of its own
        for (i = 1; i <= nt; i++) { n = TO[i]; s = TS_[n]; if (!(s in INPLAN)) { s = "gone " (TS_[n] == "-" ? "#" n : TS_[n]); if (!(s in SID)) { SID[s] = TS_[n] == "-" ? "#" n : TS_[n]; SNM[s] = (TK[n] == "task" ? "a task" : "a ticket of no step in the plan"); GONE[++ngone] = s; if (TK[n] != "task") gonet = 1 } } SOF[n] = s; STK[s] = STK[s] (STK[s] == "" ? "" : " ") n }
        for (i = 1; i <= ns; i++) step_(SO[i])
        for (i = 1; i <= ngone; i++) step_(GONE[i])
        # what each step not accepted builds on: every step not accepted it reaches (REA)
        for (i = 1; i <= ns; i++) { s = SO[i]; if (ST[s] == "accepted") continue; nq = 0; split("", sn); m = split(SB[s], a, " "); for (j = 1; j <= m; j++) if ((a[j] in INPLAN) && !(a[j] in sn)) { sn[a[j]] = 1; qq[++nq] = a[j] }
          for (h = 1; h <= nq; h++) { x = qq[h]; if (x != s && ST[x] != "accepted") { REA[s, x] = 1; NRE[s]++; HU[x]++ } m = split(SB[x], a, " "); for (j = 1; j <= m; j++) if ((a[j] in INPLAN) && !(a[j] in sn)) { sn[a[j]] = 1; qq[++nq] = a[j] } } }
        for (i = 1; i <= ns; i++) { s = SO[i]; if (ST[s] == "accepted") continue; open++; if (!NRE[s] && HU[s]) { HR[++nhr] = s; FLAG[s] = flag(nhr) }
          for (j = 1; j <= ns; j++) { x = SO[j]; if (!((s, x) in REA)) continue; y = 0; for (h = 1; h <= ns; h++) if (((s, SO[h]) in REA) && ((SO[h], x) in REA)) { y = 1; break } if (!y) ON[s, ++NON[s]] = x } }
        for (i = 1; i <= ns; i++) { s = SO[i]; if (ST[s] == "accepted" || FLAG[s] != "") continue; others++; for (j = 1; j <= nhr; j++) if ((s, HR[j]) in REA) { built++; break } }
        # the releases
        ng = 0; split("", GS); for (i = 1; i <= ns; i++) { g = gs(SO[i]); if (!(g in GS)) { GS[g] = 1; GL[++ng] = g } }
        for (i = 1; i < ng; i++) for (j = i + 1; j <= ng; j++) if (GL[j] != -1 && (GL[i] == -1 || GL[j] < GL[i])) { x = GL[i]; GL[i] = GL[j]; GL[j] = x }
        print "5. The plan: " pl(ng, "release") ", " pl(ns + 0, "step") ", " pl(ntm, "team") > TX
        print "# " mdv(TITLE) ": the plan by team\n\nDrawn at " NOWT ".\n\nViD rewrites this file at the owner\047s calls, from its records: nothing in it is to be edited here.\n\n## The plan\n\n- in all: " pl(ng, "release") ", " pl(ns + 0, "step") ", " pl(ntm, "team") > TP
        plan = "{\"releases\":["
        for (gi = 1; gi <= ng; gi++) { g = GL[gi]; split("", CC); nn = 0; fl = ""; nfl = 0; bs = ""; box = ""
          for (i = 1; i <= ns; i++) { s = SO[i]; if (gs(s) != g) continue; nn++; CC[ST[s]]++; if (ST[s] == "nobody" && FLAG[s] != "") { fl = fl (fl == "" ? "" : ", ") FLAG[s]; nfl++ } if (BLK[s] && ST[s] != "accepted") bs = bs (bs == "" ? "" : "; ") SNM[s]
            box = add(box, "{\"id\":" js(s) ",\"name\":" js(SNM[s]) ",\"state\":" js(ST[s]) ",\"fill\":" FILL[s] ",\"flag\":" js(FLAG[s]) "}") }
          say = ""
          if (CC["accepted"] == nn) say = "All accepted."
          else if (CC["unsent"] == nn) say = "None sent yet."
          else { if (CC["building"]) { w = who_(g, "building"); say = CC["building"] " being built" (w == "" ? "" : ", by " w) }
            if (CC["taken"]) { w = who_(g, "taken"); say = say (say == "" ? "" : "; ") CC["taken"] " taken" (w == "" ? "" : ", by " w) }
            if (CC["unsent"]) say = say (say == "" ? "" : "; ") CC["unsent"] " not sent yet"
            if (say != "") say = say "." }
          st = ""; if (CC["nobody"]) st = CC["nobody"] " sent and nobody has " (CC["nobody"] == 1 ? "it" : "them") (nfl ? "; " fl (nfl == 1 ? " waits" : " wait") " on nothing" : "") "."
          if (bs != "") st = st (st == "" ? "" : " ") "Blocked: " bs "."
          plan = plan (gi > 1 ? "," : "") "{\"n\":" g ",\"name\":" js(gn(g)) ",\"accepted\":" CC["accepted"] + 0 ",\"steps\":[" box "],\"say\":" js(say) ",\"stuck\":" js(st) ",\"words\":" js(g in RW ? RW[g] : "") "}"
          print rname(g) ": " CC["accepted"] + 0 " of " pl(nn, "step") " accepted." (say == "" || say == "All accepted." ? "" : " " say) (st == "" ? "" : " " st) (g in RW ? " " RW[g] : "") > TX
          # the team copy: the release, then a block a step; the release words (RW) are the owner'"'"'s alone
          mf = mdl("", "accepted", CC["accepted"] + 0 " of " pl(nn, "step")); if (say != "") mf = mdl(mf, "where it stands", mdv(say)); if (st != "") mf = mdl(mf, "stuck", mdv(st)); mdb("### " mdv(rname(g)), mf)
          for (i = 1; i <= ns; i++) { s = SO[i]; if (gs(s) != g) continue; mf = mdl(mdl("", "state", SAY[ST[s]]), "pieces done", FILL[s] "%"); if (FLAG[s] != "") mf = mdl(mf, "flag", FLAG[s]); mdb("#### " mdv(s) " · " mdv(SNM[s]), mf) } }
        plan = plan "],\"hold\":{\"open\":" open + 0 ",\"others\":" others + 0 ",\"built\":" built + 0 ",\"rows\":["
        mf = mdl(mdl(mdl("", "steps not accepted", open + 0), "other steps not accepted", others + 0), "of those, building on the steps below", built + 0); if (!nhr) mf = mdl(mf, "steps that hold the rest up", "none"); mdb("### What holds the rest up", mf)
        if (nhr) print "What holds the rest up: " pl(nhr, "step") "; " pl(open, "step") " not accepted, and " built + 0 " of the other " others + 0 " build on " (nhr == 1 ? "it" : "them") "." > TX
        for (i = 1; i <= nhr; i++) { s = HR[i]
          plan = plan (i > 1 ? "," : "") "{\"flag\":" js(FLAG[s]) ",\"id\":" js(s) ",\"name\":" js(SNM[s]) ",\"who\":" js(WHO[s]) ",\"done\":" DN[s] ",\"pieces\":" PC[s] ",\"state\":" js(ST[s]) ",\"days\":" DAYS[s] ",\"by\":" HU[s] + 0 "}"
          print FLAG[s] ". " SNM[s] " (" s "): " (WHO[s] != "" ? WHO[s] : ST[s] == "unsent" ? "not sent yet" : ST[s] == "nobody" ? "nobody has it, " pl(DAYS[s], "day") : SW[ST[s]]) (PC[s] ? ", " DN[s] " of " pl(PC[s], "piece") " done" : "") "; " HU[s] + 0 " build on it" > TX
          mf = ""; if (WHO[s] != "") mf = mdl(mf, "who", mdv(WHO[s])); mf = mdl(mdl(mdl(mdl(mf, "pieces", DN[s] " of " PC[s] " done"), "state", SAY[ST[s]]), "days since sent", DAYS[s]), "steps that build on it", HU[s] + 0)
          mdb("#### " FLAG[s] " · " mdv(s) " · " mdv(SNM[s]), mf) }
        plan = plan "]}}"
        # the teams, each its releases, each the tracks of the team; a lane no team holds, then a ticket of no step, after
        teams = ""; for (i = 1; i <= ns; i++) STT[SO[i]] = (SL[SO[i]] in LT) ? LT[SL[SO[i]]] : ""
        for (ti = 1; ti <= ntm + 2; ti++) { tm = (ti > ntm ? "" : TM[ti]); nn = 0; split("", A)
          if (ti == ntm + 2) for (i = 1; i <= ngone; i++) A[++nn] = GONE[i]; else for (i = 1; i <= ns; i++) if (STT[SO[i]] == tm) A[++nn] = SO[i]
          if (ti > ntm && !nn) continue
          tn = (ti <= ntm ? nm(tm) : ti == ntm + 1 ? "Lanes no team of the setup holds" : (gonet ? "Tickets of no step in the plan" : "Tasks")); tw = (ti == ntm + 2 ? pl(nn, gonet ? "ticket" : "task") : tally(A, nn)); rel = ""
          print ++sec + 5 ". " (ti <= ntm ? "Team " : "") tn ": " tw > TX
          mf = ""; if (ti <= ntm && TAR[tm] != "-" && TAR[tm] != "") mf = mdl(mf, "area", mdv(TAR[tm])); mdb("## " mdv((ti <= ntm ? "Team " : "") tn), mdl(mf, "in all", mdv(tw)))
          if (ti == ntm + 2) { cs = ""; for (i = 1; i <= nn; i++) { cs = add(cs, card(A[i])); tline(A[i]); mdc(A[i]) } rel = "{\"n\":-1,\"name\":\"\",\"words\":\"\",\"tracks\":[{\"name\":\"\",\"cards\":[" cs "]}]}" }
          else for (gi = 1; gi <= ng; gi++) { g = GL[gi]; split("", G_); n = 0; for (i = 1; i <= nn; i++) if (gs(A[i]) == g) G_[++n] = A[i]
            if (!n) continue
            print "  " rname(g) ": " tally(G_, n) > TX; trk = ""; nlg = 0; split("", LG); mdb("### " mdv(rname(g)), mdl("", "in all", mdv(tally(G_, n))))
            if (ti <= ntm) { nlg = NL[tm]; for (j = 1; j <= nlg; j++) LO_[j] = LS[tm, j] } else for (i = 1; i <= n; i++) if (!(SL[G_[i]] in LG)) { LG[SL[G_[i]]] = 1; LO_[++nlg] = SL[G_[i]] }
            for (j = 1; j <= nlg; j++) { cs = ""; tkn_ = (ti > ntm ? "lane " LO_[j] : NL[tm] == 1 ? nm(tm) : nm(tm) ", track " j); k2_ = 0; for (i = 1; i <= n; i++) if (SL[G_[i]] == LO_[j]) k2_++
              mdb("#### " mdv(tkn_), k2_ ? "" : mdl("", "steps", "none"))
              for (i = 1; i <= n; i++) if (SL[G_[i]] == LO_[j]) { cs = add(cs, card(G_[i])); tline(G_[i]); mdc(G_[i]) }
              trk = add(trk, "{\"name\":" js(tkn_) ",\"cards\":[" cs "]}") }
            rel = add(rel, "{\"n\":" g ",\"name\":" js(gn(g)) ",\"words\":" js(tally(G_, n)) ",\"tracks\":[" trk "]}") }
          teams = add(teams, "{\"name\":" js(tn) ",\"kind\":" js(ti > ntm ? "other" : "team") ",\"area\":" js(ti > ntm || TAR[tm] == "-" ? "" : TAR[tm]) ",\"words\":" js(tw) ",\"releases\":[" rel "]}") }
        teams = "[" teams "]" }
      printf "\"plan\":%s,\n\"teams\":%s}\n", plan, teams > BD
      # ---- the sort, as it stands -------------------------------------------------------------------------------------------
      todo = ""; wait = ""; chg = ""
      for (i = 1; i <= nl; i++) { k = LK[i]; w = V[i, "what"]; if (w == "") w = V[i, "title"]
        if (k == "todo") { m = split(LI[i], b, ","); x = ""; for (j = 1; j <= m; j++) x = add(x, js(b[j])); y = ""
          for (j = 1; j <= NA[i]; j++) { z = ""; for (h = 1; h <= NC[i, j]; h++) z = add(z, js(ACH[i, j, h])); y = add(y, "{\"ask\":" js(AQ[i, j]) ",\"about\":" js(AB[i, j]) ",\"choose\":" AP[i, j] + 0 ",\"why\":" js(AW[i, j]) ",\"choices\":[" z "],\"message\":" js(AM[i, j]) "}") }
          todo = add(todo, "{\"n\":" js(LN[i]) ",\"ids\":[" x "],\"title\":" js(V[i, "title"]) ",\"do\":" js(V[i, "do"]) ",\"isNew\":" (V[i, "new"] == "" ? "false" : "true") ",\"new\":" js(V[i, "new"]) ",\"what\":" js(V[i, "what"]) ",\"asks\":[" y "],\"then\":" js(V[i, "then"]) ",\"details\":" js(V[i, "details"]) "}") }
        else if (k == "waiting") wait = add(wait, "{\"who\":" js(V[i, "who"]) ",\"what\":" js(w) ",\"since\":" js(V[i, "since"]) ",\"details\":" js(V[i, "details"]) "}")
        else if (k == "changed") chg = add(chg, js(w))
        else if (k == "later") R["later"] = add(R["later"], "{\"when\":" js(V[i, "then"]) ",\"what\":" js(w) "}")
        else if (k != "plan") R[k] = add(R[k], js(w)) }
      hold = ""; for (i = 1; i <= nh; i++) { x = HO[i]; hold = add(hold, "{\"id\":" js(x) ",\"words\":" js(HW[x]) ",\"where\":" js((x in UNS) || !(x in AT) ? "not sorted yet" : AT[x]) "}") }
      # the counts, as the call printed them, each with what it means
      M["total"] = "tests not with the team as they stand now, each counted once"; M["to-place"] = "of them with no step yet"; M["added"] = "of them added since the version the team has"; M["retired"] = "of them retired since the version the team has"
      M["restated"] = "of them reworded since their ticket was written"; M["reset"] = "of them changed since the version the team has, in no ticket"; M["unpublished"] = "of them in no ticket sent yet"; M["waiting"] = "of them waiting for your answer, in no ticket before it"
      M["critical"] = "changes that call for a re-plan now"; M["important"] = "changes that may call for a re-plan, new or changed at the last call"; M["unchanged"] = "such changes, as they were at an earlier call"; M["minor"] = "small changes, taken in at the next re-plan"; M["declined"] = "such changes you declined"
      cnt = ""; for (i = 1; i <= ncnt; i++) { k = CK[i]; if (k == "total" || CNT[k] + 0) cnt = add(cnt, "{\"n\":" CNT[k] + 0 ",\"words\":" js((k in M) ? M[k] : k) "}") }
      n = split("critical important unchanged minor declined", a, " "); for (i = 1; i <= n; i++) if (TIER[a[i]] + 0) cnt = add(cnt, "{\"n\":" TIER[a[i]] + 0 ",\"words\":" js(M[a[i]]) "}")
      if (nux) { x = ""; for (i = 1; i <= nux; i++) x = x (i > 1 ? "; " : "") UX[i]; cnt = add(cnt, "{\"n\":" nux ",\"words\":" js((nux == 1 ? "part" : "parts") " could not be read at the last call, and nothing is counted from " (nux == 1 ? "it" : "them") ": " x) "}") }
      if (nrp) { x = ""; for (i = 1; i <= nrp; i++) x = x (i > 1 ? "; " : "") RPX[i]; cnt = add(cnt, "{\"n\":" nrp ",\"words\":" js("of the team\047s report branches left out, and nothing of them counted: " x) "}") }
      if (NOPLAN) cnt = add(cnt, "{\"n\":1,\"words\":\"plan could not be read: the plan and the teams are as last worked out\"}")
      print "{\"format\":1,\"written\":" js(NOWT) ",\"title\":" js(TITLE) ",\"state\":" js(STATE == "" ? "none" : STATE) ",\"sortedAt\":" js(SAT) ",\"unsorted\":" nun + 0 "," > HD
      ask = ""; for (i = 1; i <= nask; i++) ask = add(ask, "{\"what\":" js(ASKW[i]) ",\"command\":" js(ASKC[i]) "}"); pask = ""; for (i = 1; i <= npask; i++) pask = add(pask, js(PASK[i]))
      print "\"todo\":[" todo "],\"waiting\":[" wait "],\"changed\":[" chg "],\"asks\":[" ask "],\"pieceAsks\":[" pask "]," > HD
      print "\"rest\":{\"vid\":[" R["vid"] "],\"later\":[" R["later"] "],\"team\":[" R["team"] "],\"suggested\":[" R["suggested"] "],\"leftOut\":[" R["left-out"] "],\"holds\":[" hold "],\"counts\":[" cnt "]}," > HD
    }' "$T/f"
  # a plan that could not be read: the plan and the teams last written stand
  if [ -n "$NOP" ] && [ -f "$LJ" ] && grep -q '^"plan":' "$LJ" && grep -q '^"teams":.*}$' "$LJ"; then grep -E '^"(plan|teams)":' "$LJ" > "$T/board"; fi; }

# EW-4.7 (ENGINEERS-WATCH): board, the watch board's body (`vid: watch board`, the form line for line), printed, for github.sh board-sync: from the
# records next-page.sh reads for the owner's panel in GitHub manual (the sort's items, the plan's steps, STAGES.md, the accepted records, the
# log), in both modes. Questions carry the ruling in ViD's words (the answer's result), never the owner's own. Past GitHub's body limit (65,536
# characters) the oldest answered question lines go first, then the oldest done lines. as-of: is the time of the call
board() { bsteps || ref 'the plan could not be read'; PXB=$(skey labels-prefix); MD=auto; ! manual || MD=manual
  SR=$(skey spec-repo); SP=$(skey spec-path); [ "$(skey layout)" != one ] || SR=$(skey repo)
  sh "$HERE/queue.sh" keys > "$T/qk" 2>/dev/null || : > "$T/qk"; { cat "$D/merges" 2>/dev/null || :; } > "$T/mg"; { cat .vid/tw/handed 2>/dev/null || :; } > "$T/hd"
  { cat "$LOG" 2>/dev/null || :; } > "$T/lg"; { cat "$RD" 2>/dev/null || :; } > "$T/rd"; { cat "$QD/ids" 2>/dev/null || :; } > "$T/ids"; { cat "$QD/answers" 2>/dev/null || :; } > "$T/an"
  { cat "$QD/questions" 2>/dev/null || :; } > "$T/qq"; { cat "$QD/own" 2>/dev/null || :; } > "$T/ow"; { if manual; then _ba=$(applied); [ -z "$_ba" ] || git show "$_ba:./STAGES.md" 2>/dev/null; else cat STAGES.md 2>/dev/null; fi; } > "$T/stg" || :; grep -E '^step-start ' .vid/metrics-events 2>/dev/null > "$T/ss" || :
  { devagents 2>/dev/null | cut -f1 | while read -r _n; do dtoken "$_n"; done; } | paste -sd ' ' - > "$T/dv"
  # who holds each step and why a step not started waits: the DevAgent of its lane's holder at the last label pass (.vid/decide/step-holders,
  # its token read back to its name); for a step not closed whose builds-on steps are all closed (a step not started, withdrawn ones
  # included, uses it), in GitHub auto alone, its readiness as
  # plan.sh ready gives it (to read, a finding to settle, or waiting on an owner's answer: never the question itself)
  { devagents 2>/dev/null || :; } | awk -F'\t' 'NR == FNR { if ($2 != "-") N[$2] = $1; next } $3 != "" && $3 != "-" { print $1 "\t" (($3 in N) ? N[$3] : $3) }' - "$D/step-holders" 2>/dev/null > "$T/sh" || :
  : > "$T/rr"; if [ "$MD" = auto ]; then
    awk -F'\t' -v HD="$T/hd" 'BEGIN { while ((getline l < HD) > 0) { split(l, x, " "); if (x[1] == "closed") CL[x[2]] = 1 } }
      ($1 in CL) { next } { n = split($5, b, /[ ,]+/); for (j = 1; j <= n; j++) if (b[j] != "" && b[j] != "-" && !(b[j] in CL)) next; print $1 }' "$T/bs" |
    while read -r _s; do sh "$HERE/plan.sh" ready "$_s" > "$T/r1" 2> /dev/null && continue
      if grep -q '^unread' "$T/r1"; then _w='the readiness to read'; elif grep -q '^open ' "$T/r1"; then _w='a readiness finding to settle'
      elif grep -q '^waiting ' "$T/r1"; then _w="waiting on an owner's answer"; else continue; fi; printf '%s\t%s\n' "$_s" "$_w"; done > "$T/rr"; fi
  # BL2-1 D4: each stage's newest candidate with an ask, `<N> <c>` (close-candidate.sh snc's rule), for the closed rule below
  for _s in $(ls "$D/stage" 2>/dev/null | grep -E '^[0-9]+$'); do _c=''; for _k in $(ls "$D/stage/$_s" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do
      if [ -f "$D/stage/$_s/$_k/ask" ]; then _c=$_k; fi; done; [ -z "$_c" ] || printf '%s %s\n' "$_s" "$_c"; done > "$T/snc"
  { printf 'vid: watch board\nlabels-prefix: %s\nmode: %s\nas-of: %s\nspec: %s %s\n' "$PXB" "$MD" "$(now)" "${SR:--}" "${SP:--}"
  grep '^watcher:' .vid/tw/settings 2>/dev/null || :; grep '^team-lead:' .vid/tw/settings 2>/dev/null | head -n 1 || :
  if [ "$MD" = auto ]; then echo 'run: ViD decides each ask and records each merge at its round; the DevAgents build the tickets'; else echo 'run: ViD reads at each call the owner makes; the team builds the tickets'; fi
  awk -F'\t' -v CS="$(sed -n 's/^stage:[[:space:]]*\([0-9][0-9]*\).*/\1/p' .vid/RUN-STATE.md 2>/dev/null | head -n 1)" -v DV="$(cat "$T/dv")" -v SD="$D/stage" -v TB="$T" "$(cat "$HERE/lib/board.awk")"'
    function rd(f, a,   l, k) { k = 0; while ((getline l < f) > 0) a[++k] = l; close(f); return k }
    function ex(f) { if ((getline _x < f) >= 0) { close(f); return 1 } return 0 }
    function notw(F) { return !ex(F "/w1/done") && (ex(F "/w1/none") || ex(F "/w1/limit") || ex(F "/w1/withdrawn")) }
    function cut1(s) { gsub(/[|\t\r\n]/, " ", s); return s }
    BEGIN { ns = rd(TB "/bs", S); for (i = 1; i <= ns; i++) { split(S[i], x, "\t"); id[i] = x[1]; nm[x[1]] = x[2]; n2 = split(x[4], y, " "); for (j = 1; j <= n2; j++) IP[y[j]] = 1; sg[x[1]] = x[3]; bo[x[1]] = x[5]; mo[x[1]] = x[7]; if (!(x[3] in SN)) { SN[x[3]] = 1; SO[++nst] = x[3] } }
      nh = rd(TB "/hd", H); for (i = 1; i <= nh; i++) { split(H[i], x, " "); if (x[1] == "closed") CL[x[2]] = 1; else if (x[1] == "stage-closed") { l = H[i]; if (sub(/^stage-closed [0-9]+ [|] stand-in: RM at [0-9a-f]* candidate /, "", l) && match(l, /^[0-9]+/)) LC[x[2]] = substr(l, 1, RLENGTH) } else if (x[1] == "candidate") CA[x[2]] = 1; else if (x[1] == "row") RW[x[2]] = x[3] }
      # RUN-FIXES-22, 6: rung 5 where rung 4 holds and the walk of the newest candidate has its end (walk.sh wfin); the grade gives no rung.
      # An end that is no walk done is said, `; not walked`, at rung 5 and once the stage is closed, there of its newest candidate with an ask
      # BL2-1 D4: closed when the newest stage-closed line with a candidate part names the newest candidate with an ask (close-end.sh
      # sclosed, snc); one that names an older candidate is a reopened stage, drawn closing; a line with no candidate part closes nothing
      nc = rd(TB "/snc", NC0); for (i = 1; i <= nc; i++) { split(NC0[i], x, " "); NC[x[1]] = x[2] }
      for (s in LC) { if ((s in NC) && LC[s] + 0 == NC[s] + 0) SC[s] = 1; else RO[s] = 1 }
      nl = rd(TB "/lg", G); for (i = 1; i <= nl; i++) { split(G[i], x, " "); at = ""; st = ""; for (j = 3; j in x; j++) { if (x[j] ~ /^at=/) at = substr(x[j], 4); if (x[j] ~ /^step=/) st = substr(x[j], 6) }
          if (x[1] == "published") { PB[x[2]] = 1; delete WD[x[2]]; if (st != "") { TK[st] = x[2]; TS[x[2]] = st } } else if (x[1] == "withdrawn") WD[x[2]] = 1 }
      nm2 = rd(TB "/mg", M); for (i = 1; i <= nm2; i++) { split(M[i], x, "\t"); if (x[2] ~ /^[0-9]+$/) MG[x[2]] = 1 }
      nr = rd(TB "/rd", RR); for (i = 1; i <= nr; i++) { split(RR[i], x, "\t"); if (x[1] == "open" && x[3] != "-") { PR[x[3]] = x[2]; if (x[7] + 0 > x[8] + 0) AS[x[3]] = 1 } }
      nn = rd(TB "/ss", SS); for (i = 1; i <= nn; i++) if (match(SS[i], / step=[^ ]+/)) STA[substr(SS[i], RSTART + 6, RLENGTH - 6)] = 1
      nh2 = rd(TB "/sh", HS); for (i = 1; i <= nh2; i++) { split(HS[i], x, "\t"); HN[x[1]] = x[2] } nr2 = rd(TB "/rr", RQ); for (i = 1; i <= nr2; i++) { split(RQ[i], x, "\t"); RDY[x[1]] = x[2] }
      ng = rd(TB "/stg", GS); for (i = 1; i <= ng; i++) { l = GS[i]; if (l !~ /^[ \t|]*STAGE-[0-9]+/) continue; n2 = split(l, y, "|"); k = ""; w = ""; for (j = 1; j <= n2; j++) { v = y[j]; gsub(/^[ \t]+|[ \t]+$/, "", v); if (v == "") continue; if (k == "") { k = v; sub(/^STAGE-0*/, "", k); if (k == "") k = 0 } else if (w == "") w = v } if (k != "") SNM[k] = w } }
    END { first = ""; last = ""; for (i = 1; i <= nst; i++) { s = SO[i]; if (s !~ /^[0-9]+$/) continue; if (first == "" || s + 0 < first + 0) first = s; if (last == "" || s + 0 > last + 0) last = s }
      sc = 0; for (i = 1; i <= nst; i++) if (SO[i] in SC) sc++; cs = 0; for (i = 1; i <= ns; i++) if (id[i] in CL) cs++
      tk = 0; to = 0; for (t in PB) if (!(t in WD)) { tk++; if (!(t in MG)) to++; if (t in TS) UP[TS[t]] = 1 } mk = 0; for (t in MG) mk++; ra = 0; for (r in RW) if ((r in IP) && RW[r] ~ /^(accepted|accepted-by-ruling|paid|known-limit)$/) ra++
      wt = 0; while ((getline l < (TB "/qk")) > 0) { split(l, x, "\t"); if (!staysopen(x[3])) wt++ } close(TB "/qk")
      printf "counts: stage %s of %s-%s | stages closed %d of %d | steps closed %d of %d | tickets %d (%d open) | merged %d | rows accepted %d | waiting %d | devagents %s\n", (CS == "" ? "-" : CS), first, last, sc, nst, cs, ns, tk, to, mk, ra, wt, (DV == "" ? "-" : DV)
      k = 0; for (i = 1; i <= ns && k < 5; i++) { s = id[i]; t = TK[s]; if (t == "" || (t in WD) || (t in MG) || (s in CL)) continue; k++; print "now: " s " " cut1(nm[s]) ", ticket #" t ((t in AS) ? ", its head asked" : (t in PR) ? ", pull request #" PR[t] " open" : ", being built") }
      k = 0; for (i = 1; i <= ns && k < 5; i++) { s = id[i]; if ((s in TK) || (s in STA) || (s in CL)) continue; k++; print "next: " s " " cut1(nm[s]) }
      # LIVE-PANELS §8: building is the stage RUN-STATE names, and any other with a step closed or a step with a ticket not withdrawn (ub)
      for (i = 1; i <= nst; i++) { s = SO[i]; n0 = 0; c0 = 0; ub = 0; for (j = 1; j <= ns; j++) if (sg[id[j]] == s) { n0++; if (id[j] in CL) c0++; if ((id[j] in CL) || (id[j] in UP)) ub = 1 }
        st = (s in SC) ? "closed" : (s in CA) || (s in RO) ? "closing" : (s == CS || ub) ? "building" : "later"
        rg = 0; dr = 0; nk = 0; if (s in SC) { rg = 6; nk = notw(SD "/" s "/" NC[s]) } else { c = ""; for (j = 1; j <= 99; j++) if (ex(SD "/" s "/" j "/named")) c = j; if (c != "") { rg = 1; F = SD "/" s "/" c; if (ex(F "/passed")) rg = 2; if (ex(F "/d1/passed")) rg = 3; if (ex(F "/cs/passed")) { rg = 4; nk = notw(F); if (nk || ex(F "/w1/done")) rg = 5 }
            nw = rd(F "/withdrawn", WL); if (nw && WL[1] ~ /^dropped /) { dr = 1; for (j = 2; j <= nw; j++) if (WL[j] ~ /^off /) dr = 0 }; if (dr) rg = nk = 0 } }   # PD-6: the owner dropped its run
        print "stage: " s " | " cut1(SNM[s] == "" ? "Stage " s : SNM[s]) " | " st " | " rg " | steps " c0 " of " n0 " closed" (dr ? "; its full run dropped on the owner'"'"'s word, not closed" : "") (nk ? "; not walked" : "") }
      for (i = 1; i <= ns; i++) { s = id[i]; w = 1; n2 = split(bo[s], b, /[ ,]+/); for (j = 1; j <= n2; j++) if ((b[j] in WV) && sg[b[j]] == sg[s] && WV[b[j]] + 1 > w) w = WV[b[j]] + 1; WV[s] = w; t = TK[s]
        st = (s in CL) ? "closed" : (t != "" && (t in MG)) ? "merged" : (t != "" && (t in AS)) ? "asking" : (t != "" && !(t in WD)) ? "building" : "after"
        # at its end, its DevAgent (a step not done) and why it waits (a step not started): the steps it builds on not yet closed, its
        # readiness, else waiting to start (the round'"'"'s own reasons: the open-ticket limit, a lane with no holder, the stage'"'"'s admission)
        dv = (st == "closed" || st == "merged" || !(s in HN)) ? "-" : cut1(HN[s]); wt = "-"
        if (st == "after") { ob = ""; for (j = 1; j <= n2; j++) if (b[j] != "" && b[j] != "-" && !(b[j] in CL)) ob = ob (ob == "" ? "" : " ") b[j]; wt = (ob != "") ? "after " ob : (s in RDY) ? RDY[s] : "waiting to start" }
        print "step: " s " | stage " sg[s] " | " cut1(nm[s]) " | modules: " (mo[s] == "" ? "-" : mo[s]) " | builds-on: " (bo[s] == "" || bo[s] == "-" ? "-" : bo[s]) " | wave " w " | " st " | #" (t == "" ? "-" : t) " | #" ((t != "" && (t in PR)) ? PR[t] : "-") " | devagent: " dv " | waits: " wt }
    }' /dev/null; } > "$T/b1"
  # item: each open finding item of the owner's list, its stage, the queue's words and the watch findings that are its evidence
  awk -F'\t' -v SF="$T/bs" -v LG="$T/lg" 'BEGIN { while ((getline l < SF) > 0) { split(l, x, "\t"); G[x[1]] = x[3] } while ((getline l < LG) > 0) { split(l, x, " "); if (x[1] == "published") for (j = 3; j in x; j++) if (x[j] ~ /^step=/) TS[x[2]] = substr(x[j], 6) } }
    $1 ~ /^(finding|findings|stage|grade|watch):/ { split($1, k, ":"); w = $3; gsub(/[|\r\n]/, " ", w); s = "-"; if (k[1] == "stage") s = k[2]; else if (k[1] == "finding" || k[1] == "findings") s = (k[2] in TS) ? G[TS[k[2]]] : "-"; else if (k[1] == "watch" && match(w, / · stage [0-9]+ /)) s = substr(w, RSTART + 9, RLENGTH - 10)
      e = ""; if (match(w, / · evidence:( #[0-9]+)+/)) { e = substr(w, RSTART + 13, RLENGTH - 13) } print "item: " $1 " | stage " s " | " w " | evidence:" (e == "" ? " -" : e) }' "$T/qk" > "$T/bi"
  # question: each line of the owner's queue, by its Q number: what it asked, and the ruling in ViD's words (the answer's result), or waiting
  awk -F'\t' -v QK="$T/qk" -v AN="$T/an" -v QQ="$T/qq" -v OW="$T/ow" 'BEGIN { while ((getline l < QK) > 0) { split(l, x, "\t"); W[x[1]] = x[3] } while ((getline l < AN) > 0) { split(l, x, "\t"); R[x[2]] = x[6] } while ((getline l < QQ) > 0) { split(l, x, "\t"); QW["question:" x[1]] = x[3] } while ((getline l < OW) > 0) { split(l, x, "\t"); QW["own:" x[1]] = x[4] } }
    { k = $1; q = $2; a = (k in W) ? W[k] : (k in QW) ? QW[k] : k; gsub(/[|\r\n]/, " ", a); r = (k in W) ? "waiting" : (k in R) ? R[k] : "closed"; gsub(/[|\r\n]/, " ", r); n = q; sub(/^Q/, "", n); print n "\t" ((k in W) ? 1 : 0) "\tquestion: " q " | " a " | " r }' "$T/ids" | sort -t"$TAB" -k1,1n > "$T/bq"
  # done: each publish, withdrawal, (PD-10) acceptance (accepted-at, a line a ticket) and (RUN-FIXES-22, 9) close of a stage (its event), oldest first
  { awk -v AF="$D/accepted-at" -v EF=.vid/metrics-events 'function put(t, w, i) { for (i = n++; i > 0 && A[i] > t; i--) { A[i + 1] = A[i]; W[i + 1] = W[i] } A[i + 1] = t; W[i + 1] = w }
    $1 == "published" || $1 == "withdrawn" { at = ""; st = ""; for (j = 3; j <= NF; j++) { if ($j ~ /^at=/) at = substr($j, 4); if ($j ~ /^step=/) st = substr($j, 6) } if (st != "") ST[$2] = st; put(at, "ticket #" $2 " " $1 (st != "" && $1 == "published" ? " for " st : "")) }
    END { while ((getline l < AF) > 0) { k = split(l, x, " "); if (x[k] ~ /^at=/) put(substr(x[k], 4), "ticket #" x[2] " accepted" ((x[2] in ST) ? " for " ST[x[2]] : "")) }
      while ((getline l < EF) > 0) if (l ~ /^stage-closed n=[0-9]+ .* at=[^ ]+$/) { split(l, x, /[ =]/); at = l; sub(/^.* at=/, "", at); put(at, "stage " x[3] " closed") }
      for (i = 1; i <= n; i++) print "done: " A[i] " | " W[i] }' "$T/lg"; } > "$T/bd"
  # the limit: the oldest answered questions go first, then the oldest done lines
  while [ $(( $(cat "$T/b1" "$T/bi" | wc -c) + $(cut -f3- "$T/bq" | wc -c) + $(wc -c < "$T/bd") )) -gt 65536 ]; do
    if grep -q "^[0-9]*${TAB}0${TAB}" "$T/bq"; then awk -F'\t' '$2 == 0 && !d { d = 1; next } { print }' "$T/bq" > "$T/bq2"; mv "$T/bq2" "$T/bq"
    elif [ -s "$T/bd" ]; then sed 1d "$T/bd" > "$T/bd2"; mv "$T/bd2" "$T/bd"; else break; fi; done
  cat "$T/b1" "$T/bi"; cut -f3- "$T/bq"; cat "$T/bd"; }

# BL-B5: console, ViD's console's file (the header). Made whole at every call, its board's steps from the keyed plan cache (plan_), every
# other part read from its records as they stand; the file is written only when it differs from the one in place but for its time and
# the board's as-of. Values reach awk through its environment (ENVIRON), never -v, so a backslash in a title, a why or a path stays as it is
CJ=.vid/face/console.json; CFL=.vid/console.failed; DVF=.vid/face/devagents
# BL-B5: vcards, the Decisions view's cards from ViD's own decision records, read here and nowhere else (no GitHub read), one JSON object
# a line into $T/cards, newest first (by the record's own time; a record with none after): DECISIONS.md's entries (P, or B where the line
# is the dev side's), ViD's newest decision on each ask (.vid/decide/last-*, its pr-/step- decision file; A), each row's newest decision
# (.vid/decide/state; A), the rulings (.vid/decide/rulings; O, or A where ViD made them), the re-plans (plan-change events, with their
# .vid/plans/decisions/ record; B, the plan's family nearest a build decision) and the owner's questions with their rulings (the board's
# question lines, O). A field no record gives is left empty
# (last-<ask> keeps the whole head; decide.sh names the decision file, and keys the log, by its first 12 characters, as every reader cuts it)
vcards() { for _f in "$D"/last-*; do [ -f "$_f" ] || continue; _k=${_f##*/last-}; _h=$(sed -n 1p "$_f" | cut -c1-12); if [ -f "$D/$_k-$_h.txt" ]; then printf '%s\t%s\t%s\n' "$_k" "$_h" "$D/$_k-$_h.txt"; fi; done > "$T/vlast"
  VC_DM=DECISIONS.md VC_LAST="$T/vlast" VC_LOG="$D/log" VC_STATE="$D/state" VC_RUL="$D/rulings" VC_EV=.vid/metrics-events VC_PD=.vid/plans/decisions VC_BF="$T/bb" \
    awk "$(cat "$HERE/lib/board.awk")"'
    function card(when, id, fam, what, who, why, mod, moved) { printf "%s\t%09d\t{\"id\":%s,\"family\":%s,\"what\":%s,\"who\":%s,\"why\":%s,\"when\":%s,\"module\":%s,\"moved\":%s}\n", when, ++SEQ, js(id), js(fam), js(what), js(who), js(why), js(when), js(mod), js(moved) }
    function fld(s, k,   t) { if (!match(s, " [|] " k ": ")) return ""; t = substr(s, RSTART + RLENGTH); sub(/ [|] .*/, "", t); return tr(t) }
    function kv(s, k,   t) { if (!match(s, "(^| )" k "=")) return ""; t = substr(s, RSTART + RLENGTH); if (t ~ /^"/) { t = substr(t, 2); sub(/".*/, "", t) } else sub(/ .*/, "", t); return t }
    BEGIN { f = ENVIRON["VC_DM"]
      while ((getline l < f) > 0) { if (!match(l, /^- \*\*D-[0-9]+\*\* /)) continue; id = substr(l, 5, RLENGTH - 7); rest = substr(l, RLENGTH + 1)
        what = rest; sub(/ [|] (why|enforced|applies-to|scope|origin|replaced-by): .*/, "", what); why = fld(rest, "why"); ds = (rest ~ /[|] origin: dev-side/)
        who = ds ? "the dev side" : (rest ~ /[|] origin: proposal/) ? "a default ViD chose (origin: proposal)" : "the spec (DECISIONS.md)"
        if (match(rest, /decided by [A-Za-z0-9-]+/)) { who = substr(rest, RSTART + 11, RLENGTH - 11) " (decided by), the dev side"; sub(/ *— *decided by [A-Za-z0-9-]+ *$/, "", why) }
        mod = ""; n = split(fld(rest, "applies-to"), g, /[, ]+/); for (j = 1; j <= n && mod == ""; j++) if (g[j] != "" && g[j] !~ /^[A-Z]+-[0-9]+$/) { mod = g[j]; gsub(/\./, "/", mod) }
        rb = fld(rest, "replaced-by"); card("", id, ds ? "B" : "P", tr(what), who, why, mod, rb == "" ? "" : "replaced by " rb) } close(f)
      # the log: each row decision with its time, the newest time of an ask head and of a row
      f = ENVIRON["VC_LOG"]; while ((getline l < f) > 0) { split(l, a, "\t"); AT[a[2], a[3]] = a[1]; RTM[a[4]] = a[1] } close(f)
      f = ENVIRON["VC_LAST"]; while ((getline l < f) > 0) { split(l, a, "\t"); k = a[1]; h = a[2]; p = k; sub(/^pr-/, "", p); w = ""; t1 = ""; n = 0
        while ((getline x < a[3]) > 0) { n++; if (n == 2) { t1 = x; sub(/^ticket: /, "", t1) } else if (n > 2 && x != "") w = w (w == "" ? "" : "; ") x } close(a[3])
        card(AT[p, h], (k ~ /^pr-/ ? "ac#" p : "ac " k), "A", (k ~ /^pr-/ ? "#" p : k) " at " substr(h, 1, 12) ": " t1, "ViD (vid: decision at " substr(h, 1, 12) ")", w, "", "") } close(f)
      f = ENVIRON["VC_STATE"]; while ((getline l < f) > 0) { split(l, a, "\t"); if (a[1] == "") continue; card(RTM[a[1]], a[1], "A", a[1] " " a[2], "ViD (its newest decision on the row)", a[3], "", "") } close(f)
      f = ENVIRON["VC_RUL"]; while ((getline l < f) > 0) { split(l, a, "\t"); if (a[2] == "") continue; RN[a[2]]++
        card(a[1], a[2] " ruling " RN[a[2]], a[5] == "owner" ? "O" : "A", a[2] " " a[3] (a[4] == "" ? "" : ": " a[4]), a[5] == "owner" ? "the owner (a held row’s ruling)" : a[5] == "decide" ? "ViD (decide.sh)" : a[5], "", "", "") } close(f)
      f = ENVIRON["VC_EV"]; while ((getline l < f) > 0) { if (l !~ /^plan-change /) continue; d = kv(l, "decision"); y = ""; g1 = ENVIRON["VC_PD"] "/" d ".why"
        while ((getline x < g1) > 0) if (x ~ /^(trigger|evidence|expect)=/ && x !~ /=-?$/) { sub(/=/, " ", x); y = y (y == "" ? "" : "; ") x } close(g1)
        card(kv(l, "at"), d, "B", kv(l, "why"), "ViD (a re-plan: " kv(l, "what") ")", y, "", "") } close(f)
      body = ""; f = ENVIRON["VC_BF"]; while ((getline l < f) > 0) body = body (body == "" ? "" : "\036") l; close(f)
      if (body != "") { bdparse(body); for (i = 1; i <= NBQ; i++) card("", "own " BQ[i], "O", BQA[i], BQR[i] == "waiting" ? "waiting on the owner" : "the owner (the board, in ViD’s words)", BQR[i], "", "") } }' < /dev/null 2> "$T/vce" | sort -t "$TAB" -k1,1r -k2,2n | cut -f3- > "$T/cards"; }

# msgs: the messages of the DevAgent communication design §3.8, one line of checks/tell.sh into $T/msg, empty while none was sent
msgs() { : > "$T/msg"; [ ! -s .vid/tell/log ] || sh "$HERE/tell.sh" json > "$T/msg" 2>/dev/null || : > "$T/msg"; }
cfail() { printf '%s %s\n' "$(now)" "$1" | put "$CFL" 2> /dev/null || :; echo "ViD next-page: console failed — $1" >&2; exit 1; }
# crepo: the code repository's name, ARCHITECTURE.md's vid-code block's repo:, else the settings'; empty where neither names one
crepo() { _r=$({ [ -f ARCHITECTURE.md ] && sed -n '/^```vid-code[[:space:]]*$/,/^```[[:space:]]*$/p' ARCHITECTURE.md | sed -n 's/^repo:[[:space:]]*//p' | head -n 1 | sed 's/[[:space:]]*$//'; } || :)
  [ -n "$_r" ] || _r=$(skey repo); printf '%s\n' "$_r"; }
console_() { _gm=$(ghmode); [ "$_gm" = auto ] || ref "ViD's console is GitHub auto's alone (lib.sh ghmode: $_gm): nothing written"
  # the board: this script's own body, or null with its one line
  BW=''; if ( board ) > "$T/bb" 2> "$T/be"; then :; else BW=$(grep -v '^[[:space:]]*$' "$T/be" | tail -n 1 | sed 's/^ViD next-page: //'); BW=${BW:-the board could not be made}; : > "$T/bb"; fi
  if [ -f "$T/bs" ]; then pace_ "$T/bs"; else pace_ none; fi || :   # the steps the board read
  vcards || cfail "the decisions could not be read: $(head -n 1 "$T/vce" 2>/dev/null)"
  title=$({ git show HEAD:PRD.md 2>/dev/null || cat PRD.md 2>/dev/null || true; } | sed -n '1s/^# //p' | sed 's/[[:space:]]*—[[:space:]]*PRD[[:space:]]*$//')
  # the re-plans after the plan's first, newest first; each stage's newest candidate with a summary, newest stage first
  { grep '^plan-change ' .vid/metrics-events 2>/dev/null || :; } | sed 1d > "$T/pc"
  for _d in .vid/decide/stage/*; do _n=${_d##*/}; case $_n in ''|*[!0-9]*) continue ;; esac; _c=''
    for _x in $(ls "$_d" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f "$_d/$_x/ask" ] && _c=$_x; done
    [ -n "$_c" ] && [ -f "$_d/$_c/summary.md" ] && printf '%s\t%s\t%s\n' "$_n" "$_c" "$_d/$_c/summary.md"; done | sort -t"$TAB" -k1,1nr > "$T/st"
  # BL2-1 D3.5: the DevAgents registered with the project, in the registry's order (lib.sh devagents), each with its view as ViD last read
  # it from GitHub (watch.sh views, in .vid/face/devagents/, by its token), never a file of a DevAgent's or an engineer's folder
  { devagents 2>/dev/null || :; } | cut -f1,2 > "$T/dn"
  msgs; _ra=$(cut -f2 "$DVF/readat" 2>/dev/null || :); _wy=$(sed -n 1p "$DVF/why" 2>/dev/null || :)
  _o=''; [ ! -f "$D/completion.md" ] || _o=$(sed -n '1s/[[:space:]]*$//p' "$D/completion.outcome" 2>/dev/null || :); [ -n "$_o" ] || _o=unknown
  : > "$T/wh"; [ "$_o" != met ] || { _n=$(sed -n 's/^stage-closed \([0-9][0-9]*\) .*/\1/p' .vid/tw/handed 2>/dev/null | sort -n | tail -n 1); [ -z "$_n" ] || sh "$HERE/queue.sh" addresses "$_n" > "$T/wh" 2>/dev/null || : > "$T/wh"; }
  VC_BF="$T/bb" VC_BW="$BW" VC_TI="${title:-ViD project}" VC_NOW="$(now)" VC_PC="$T/pc" VC_ST="$T/st" VC_QM="$D/queue.md" VC_QH="$D/queue.html" \
    VC_CM="$D/completion.md" VC_CP="$D/completion.md" VC_CO="$_o" VC_CA="$T/cards" VC_DN="$T/dn" VC_MS="$T/msg" VC_PL="$T/pace" VC_WH="$T/wh" \
    VC_DV="$DVF" VC_RA="$_ra" VC_WY="$_wy" VC_RP="$(crepo)" awk "$(cat "$HERE/lib/board.awk")"'
    # a record whole, as a JSON string: every byte as it stands, its newlines and the line ending it kept
    function jsm(s,   i, c, o) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/\n/, "\\n", s); gsub(/\r/, "\\r", s); gsub(/\t/, "\\t", s)
      if (s ~ /[\001-\037]/) { o = ""; for (i = 1; i <= length(s); i++) { c = substr(s, i, 1); o = o (c ~ /[\001-\037]/ ? sprintf("\\u%04x", index(CTL, c)) : c) } s = o } return "\"" s "\"" }
    function jfile(f,   rs, l, s, n) { rs = RS; RS = "\001"; s = ""; n = 0; while ((getline l < f) > 0) s = s (n++ ? "\001" : "") l; close(f); RS = rs; return jsm(s) }
    function has(f,   l, r) { r = (getline l < f); close(f); return r >= 0 }
    # BL2-1 D3.5: whole(<view>), a view counts only whole: one object, its strings closed and each { or [ closed by its own } or ],
    # the first { closed by its last character alone, so a view cut off before its end, though it ends in a nested }, is none
    function whole(s,   r, i, c, st, n) { r = s; gsub(/\\./, "", r); gsub(/"[^"]*"/, "", r); if (index(r, "\"") || substr(r, 1, 1) != "{") return 0
      st = ""; n = length(r); for (i = 1; i <= n; i++) { c = substr(r, i, 1)
        if (c == "{" || c == "[") st = st c; else if (c == "}" || c == "]") { if (st == "" || substr(st, length(st)) != (c == "}" ? "{" : "[")) return 0
          st = substr(st, 1, length(st) - 1); if (st == "" && i < n) return 0 } } return st == "" }
    BEGIN { for (i = 1; i <= 31; i++) CTL = CTL sprintf("%c", i)
      BF = ENVIRON["VC_BF"]; BW = ENVIRON["VC_BW"]; TI = ENVIRON["VC_TI"]; NOW = ENVIRON["VC_NOW"]; PC = ENVIRON["VC_PC"]; ST = ENVIRON["VC_ST"]
      QM = ENVIRON["VC_QM"]; QH = ENVIRON["VC_QH"]; CM = ENVIRON["VC_CM"]; CP = ENVIRON["VC_CP"]; CO = ENVIRON["VC_CO"]; CA = ENVIRON["VC_CA"]
      body = ""; while ((getline l < BF) > 0) body = body (body == "" ? "" : "\036") l; close(BF)
      o = "{\"format\":1,\"kind\":\"vid\",\"written\":" js(NOW) ",\"title\":" js(TI) ",\"repo\":" js(ENVIRON["VC_RP"])
      # the DevAgent console'"'"'s own fields, as ViD fills them: the project'"'"'s, no DevAgent'"'"'s; its cards from ViD'"'"'s decision records
      o = o ",\"mode\":\"auto\",\"name\":\"\",\"login\":\"\",\"lanes\":[],\"keeps\":\"\",\"project\":" js(TI) ",\"stage\":\"\",\"about\":\"\",\"projectRight\":true"
      o = o ",\"notes\":{\"saved\":\"\",\"behind\":false,\"why\":\"\"},\"counts\":{\"held\":0,\"open\":0,\"merged\":0,\"mergedOf\":0,\"agents\":0,\"runs\":0,\"testMinutes\":0,\"questions\":0,\"answered\":0,\"lost\":0,\"newForYou\":0}"
      o = o ",\"now\":[],\"next\":[],\"tickets\":[],\"agents\":[],\"runs\":[],\"log\":[],\"logMore\":0,\"questions\":[],\"questionsMore\":0,\"standIns\":[],\"hours\":0,\"form\":null,\"cards\":["
      k = 0; while ((getline l < CA) > 0) o = o (k++ ? "," : "") l; close(CA); o = o "]"
      if (body != "") { bdparse(body); o = o ",\"board\":" bdjson(TI) ",\"boardWhy\":\"\"" } else o = o ",\"board\":null,\"boardWhy\":" js(BW)
      o = o ",\"findings\":" (has(QM) ? "{\"md\":" jfile(QM) ",\"path\":" js(QH) "}" : "null")
      n = 0; while ((getline l < PC) > 0) P[++n] = l; close(PC); o = o ",\"replans\":["
      for (i = n; i >= 1; i--) { l = P[i]; w = l; sub(/^plan-change what=/, "", w); sub(/ .*/, "", w); a = l; sub(/.* at=/, "", a); y = ""
        if (match(l, / why="/)) { y = substr(l, RSTART + 6); sub(/" at=[^ ]*$/, "", y); sub(/"$/, "", y) }
        o = o (i < n ? "," : "") "{\"at\":" js(a) ",\"what\":" js(w) ",\"why\":" js(y) "}" }
      o = o "],\"stages\":["; k = 0; while ((getline l < ST) > 0) { split(l, x, "\t"); nm = ""; for (j = 1; j <= NBST; j++) if (BSN[j] == x[1]) nm = BSNM[j]
        o = o (k++ ? "," : "") "{\"n\":" (x[1] + 0) ",\"name\":" js(nm) ",\"candidate\":" (x[2] + 0) ",\"md\":" jfile(x[3]) ",\"path\":" js(x[3]) "}" } close(ST)
      o = o "],\"completion\":" (has(CM) ? "{\"md\":" jfile(CM) ",\"outcome\":" js(CO) ",\"path\":" js(CP) "}" : "null")
      k = 0; while ((getline l < ENVIRON["VC_WH"]) > 0) o = o (k++ ? "," : ",\"where\":[") js(l); if (k) o = o "]"
      if ((getline l < ENVIRON["VC_PL"]) > 0) { sub(/,$/, "", l); o = o "," l }   # PACE-TAB
      if ((getline l < ENVIRON["VC_MS"]) > 0) { sub(/,$/, "", l); o = o "," l }
      # BL2-1 D3.5: the view file of each DevAgent whole, its lines joined (a view is one JSON object, format 1, as watch.sh writes it),
      # posted its notes.saved; with none, null and why: the line of the failed read, else nothing of it posted once a read stands, else no read
      RA = ENVIRON["VC_RA"]; WY = ENVIRON["VC_WY"]; o = o ",\"devagents\":["; k = 0
      while ((getline l < ENVIRON["VC_DN"]) > 0) { split(l, x, "\t"); if (x[1] == "" || x[1] == "-") continue; f = ENVIRON["VC_DV"] "/" (x[2] == "" ? "-" : x[2]) ".json"
        v = ""; while ((getline y < f) > 0) v = v (v == "" ? "" : " ") y; close(f); sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v)
        if (v !~ /^[{] *"format": *1 *,/ || !whole(v)) v = ""; ps = ""; if (v != "" && match(v, /"notes": *[{] *"saved": *"[^"]*"/)) { ps = substr(v, RSTART, RLENGTH); sub(/^"notes": *[{] *"saved": *"/, "", ps); sub(/"$/, "", ps) }
        w = (v != "") ? "" : (WY != "") ? WY : (RA != "") ? "DevAgent has posted nothing to GitHub yet" : "ViD has not read the DevAgents'"'"' views from GitHub yet"
        o = o (k++ ? "," : "") "{\"name\":" js(x[1]) ",\"file\":" (v == "" ? "null" : v) ",\"why\":" js(w) ",\"posted\":" js(ps) ",\"read\":" js(RA) "}" } close(ENVIRON["VC_DN"])
      print o "]}" }' > "$T/cj" 2> "$T/ce" || cfail "the file could not be made: $(head -n 1 "$T/ce")"
  # written only when it differs but for its time and the board's as-of
  _s() { sed -e 's/^{"format":1,"kind":"vid","written":"[^"]*"//' -e 's/"asOf":"[^"]*"//' "$1"; }
  if [ ! -f "$CJ" ] || [ "$(_s "$CJ" | cksum)" != "$(_s "$T/cj" | cksum)" ]; then
    { mkdir -p .vid/face && put "$CJ" < "$T/cj"; } 2> "$T/pe" || cfail "$CJ could not be written: $(sed -n 1p "$T/pe" | sed 's/^[^:]*: //')"; fi
  asked_; rm -f "$CFL"; echo "console $CJ"; }

# asked_: every question ViD put to the owner, for the pages of ViD's app (the header, at console), from the records alone. An answer is joined to its question as the
# backlog joins them (queue.sh bl_sync): the newest line of its key, and a ticket's findings, one item, by the answer to any of them, all who gave one named; an answer
# taken back stands under another key and joins none. The title is the one kept at the answer (titles, queue.sh tkeep); the words are ViD's: the open item's, else the
# backlog's, else the question's own record; both empty where ViD kept none. The board's own copies of the records are read where it made them
AJ=.vid/face/asked.json
asked_() { for _a in ids:ids an:answers qq:questions ow:own; do [ -f "$T/${_a%%:*}" ] || cat "$QD/${_a#*:}" > "$T/${_a%%:*}" 2> /dev/null || :; done; [ -f "$T/qk" ] || sh "$HERE/queue.sh" keys > "$T/qk" 2> /dev/null || :
  AK_NOW="$(now)" AK_AN="$T/an" AK_QK="$T/qk" AK_QQ="$T/qq" AK_OW="$T/ow" AK_BL="$QD/backlog" AK_TL="$QD/titles" awk -F'\t' "$(cat "$HERE/lib/board.awk")"'
    function dash(s) { return s == "-" ? "" : s }
    function put_(k, by, a) { if ((k in BS) && $1 < BS[k]) return; AT[k] = $1; AC[k] = dash($3); AW[k] = dash($4); AR[k] = dash($6); if (index(" " AB[k] " ", " " by " ") == 0) AB[k] = AB[k] (AB[k] == "" ? "" : " ") by }
    function who(b,   n, a, i, o) { n = split(b, a, " "); o = ""; for (i = 1; i <= n; i++) o = o (i > 1 ? ", and " : "") (a[i] == "owner" ? "You" : a[i] == "delegate" ? "ViD, in your place" : a[i] == "stand-in" ? "A stand-in" : a[i] == "RM" ? "ViD, by the spec" : "ViD"); return o }
    BEGIN { f = ENVIRON["AK_BL"]; while ((getline < f) > 0) if ($1 ~ /^Q/) { BW[$1] = dash($5); BS[$2] = dash($8) } close(f)
      f = ENVIRON["AK_AN"]; while ((getline < f) > 0) { if (NF < 6) continue; if ($2 !~ /^finding:[0-9]+:/) AB[$2] = ""; put_($2, $5); if ($2 ~ /^finding:[0-9]+:/) { split($2, x, ":"); AB[$2] = $5; put_("findings:" x[2], $5) } } close(f)
      f = ENVIRON["AK_QK"]; while ((getline < f) > 0) { OP[$1] = 1; W[$1] = $3 } close(f)
      f = ENVIRON["AK_QQ"]; while ((getline < f) > 0) QW["question:" $1] = $3; close(f); f = ENVIRON["AK_OW"]; while ((getline < f) > 0) QW["own:" $1] = $4; close(f)
      f = ENVIRON["AK_TL"]; while ((getline < f) > 0) { TI[$1] = $2; TA[$1] = $3 } close(f)
      printf "{\"format\":1,\"written\":%s,\"asked\":[", js(ENVIRON["AK_NOW"]) }
    NF >= 2 { k = $1; q = $2; o = (k in OP); w = o ? W[k] : (q in BW) && BW[q] != "" ? BW[q] : (k in QW) ? dash(QW[k]) : ""; h = (k in AT) && (!o || staysopen(w)); c = h ? AC[k] : ""
      printf "%s{\"q\":%s,\"key\":%s,\"open\":%s,\"asked\":%s,\"title\":%s,\"ask\":%s,\"words\":%s,\"choice\":%s,\"answer\":%s,\"result\":%s,\"who\":%s,\"when\":%s}", (m++ ? "," : ""), js(q), js(k), (o ? "true" : "false"), js($3), js((q in TI) ? TI[q] : ""), js((q in TA) ? TA[q] : ""), js(w), js(c), js(h ? AW[k] : ""), js(h ? AR[k] : ""), js(h ? who(AB[k]) : ""), js(h ? AT[k] : "") }
    END { print "]}" }' "$T/ids" > "$T/aj" 2> "$T/ae" || cfail "the questions could not be read: $(head -n 1 "$T/ae")"
  _a() { sed 's/^{"format":1,"written":"[^"]*"//' "$1" | cksum; }
  if [ ! -f "$AJ" ] || [ "$(_a "$AJ")" != "$(_a "$T/aj")" ]; then { mkdir -p .vid/face && put "$AJ" < "$T/aj"; } 2> "$T/pe" || cfail "$AJ could not be written: $(sed -n 1p "$T/pe" | sed 's/^[^:]*: //')"; fi; }

# BL2-1 D3.4: devagents_, the DevAgents' views read from GitHub by watch.sh views, in .vid/face/devagents/ (no .vid and no PRD.md there,
# so watch.sh's own refusal stands); its note holds repo: alone (ARCHITECTURE.md's vid-code block, else the settings'). Its end in ended,
# and the read the console says in readat: an `as of` read's time, or a `views unchanged` once --every had passed since the last whole
# read (the views' key was read then); a read held by --every, or one that failed, leaves readat as it was
devagents_() { _gm=$(ghmode); [ "$_gm" = auto ] || ref "the DevAgents' views are GitHub auto's alone (lib.sh ghmode: $_gm): nothing read"
  { devagents 2>/dev/null || :; } | cut -f1 | grep -qv '^-$' || ref 'no DevAgent is registered: nothing read'
  mkdir -p "$DVF" || ref "cannot write $DVF"; EV=300; trap 'exit 143' TERM HUP INT   # stopped at its limit: its temporary folder still removed
  dvend() { printf '%s\t%s\t%s\n' "$(now)" "$1" "$2" | put "$DVF/ended" || :; echo "$2"; exit "$1"; }
  _r=$(crepo); [ -n "$_r" ] || dvend 1 'views unread — the setup names no code repository'
  printf 'repo: %s\n' "$_r" > "$T/wn"; cmp -s "$T/wn" "$DVF/watch-note.txt" || put "$DVF/watch-note.txt" < "$T/wn" || dvend 1 "views unread — $DVF/watch-note.txt could not be written"
  # call-cost part 8 (§8.2): watch.sh's GitHub calls counted in this call's folder (lib.sh vcf), when there is one
  _vc=$(vcf) || _vc=''; _s=$(date +%s); _st=$(now); _rc=0; ( cd "$DVF" && VID_CALL_DIR=$_vc exec sh "$HERE/watch.sh" views --every "$EV" ) < /dev/null > "$T/vo" 2>&1 || _rc=$?
  _l=$(grep -v '^[[:space:]]*$' "$T/vo" | tail -n 1 | sed 's/^ViD watch: //'); [ "$_rc" = 0 ] || case $_l in 'views unread'*) ;; *) _l="views unread — ${_l:-watch.sh views ended $_rc}" ;; esac
  if [ "$_rc" = 0 ]; then _w=$(cut -f1 "$DVF/readat" 2>/dev/null || :); case $_w in ''|*[!0-9]*) _w=0 ;; esac
    case $_l in 'views '[0-9]*' as of '*) printf '%s\t%s\n' "$_s" "${_l##* as of }" | put "$DVF/readat" ;;
      'views unchanged') [ $((_s - _w)) -lt "$EV" ] || printf '%s\t%s\n' "$_w" "$_st" | put "$DVF/readat" ;; esac; fi
  dvend "$_rc" "$_l"; }

LN=${2:-.vid/next/lines}
case "${1:-}" in
  board) [ $# -eq 1 ] || die 'usage — sh checks/next-page.sh board'; board ;;   # EW-4.7
  console) [ $# -eq 1 ] || die 'usage — sh checks/next-page.sh console'; console_ ;;   # BL-B5
  devagents) [ $# -eq 1 ] || die 'usage — sh checks/next-page.sh devagents'; devagents_ ;;   # BL2-1 D3.4
  write) [ $# -le 2 ] || die 'usage — sh checks/next-page.sh write|text [<lines file>]'; [ $# -lt 2 ] || [ -f "$2" ] || ref "no lines file at $2"
    # call-cost part 6: the list kept in the call (its key the lines file's content, the code and the VID_ variables; its entry the files it wrote)
    lhash() { cksum "$LJ" .vid/face/team-plan.md .vid/pages/team-plan.html 2>/dev/null || :; }; _lk=''
    if dpon && dcode; then _lk=$DPD/list/$({ echo "list $VIDD_CODE"; if [ -f "$LN" ]; then git hash-object --no-filters "$LN"; else echo none; fi; dvars; [ ! -s .vid/tell/log ] || cat .vid/tell/log .vid/tell/who "$QD/questions" "$QD/answers" 2>/dev/null; } | git hash-object --stdin)
      if [ -f "$_lk" ] && [ "$(cat "$_lk")" = "$(lhash)" ]; then echo 'reused list -' >> "${DPD%/parts}/plog"; echo "list $LJ"; exit 0; fi; fi
    make "$LN"; mkdir -p .vid/face || ref 'cannot write .vid/face'
    # FP-P1 F-45: the team's copy and its page, made before anything is written; none in GitHub auto, or from a plan not read
    [ ! -f "$T/tp" ] || sh "$HERE/page.sh" "$T/tp" --out "$T/tp.html" > /dev/null || ref 'the page of the team'"'"'s copy could not be made (page.sh)'
    # the Messages section: its line after the first, only once a message was sent
    msgs; : > "$T/pace"; if [ -n "$NOP" ]; then pace_ none; elif [ -f "$T/tp" ]; then pace_ "$T/psteps"; fi || :   # PACE-TAB: GitHub manual's (NOP, and the team's copy, are its alone), before the plan's line
    if [ -s "$T/msg" ]; then { sed -n 1p "$T/head"; cat "$T/msg"; sed 1d "$T/head"; cat "$T/pace" "$T/board"; }; else cat "$T/head" "$T/pace" "$T/board"; fi | put "$LJ" || ref "$LJ could not be written"
    if [ -f "$T/tp" ]; then { put .vid/face/team-plan.md < "$T/tp" && mkdir -p .vid/pages && put .vid/pages/team-plan.html < "$T/tp.html"; } || ref 'the team'"'"'s copy could not be written'; fi
    [ "$(ghmode)" != auto ] || ( asked_ ) > /dev/null 2>&1 || :   # beside the list: a question just answered is not shown as open until the next round
    echo "list $LJ"; [ -z "$NOP" ] || exit 1
    [ -z "$_lk" ] || { mkdir -p "${_lk%/*}" && lhash > "$_lk" && echo 'worked list -' >> "${DPD%/parts}/plog"; } 2>/dev/null || : ;;
  text) [ $# -le 2 ] || die 'usage — sh checks/next-page.sh write|text [<lines file>]'; [ $# -lt 2 ] || [ -f "$2" ] || ref "no lines file at $2"
    manual || ref 'the plan and the teams are GitHub manual'"'"'s (lib.sh manual)'
    make "$LN"; [ -z "$NOP" ] || exit 1; cat "$T/text" ;;
  *) die 'usage — sh checks/next-page.sh write|text [<lines file>] | board | devagents | console' ;;
esac
exit
