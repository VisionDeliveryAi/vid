#!/bin/sh
# Purpose: what each DevAgent's reports say of its speed features, in the owner's words (AUTO-START R11): its test files side by side, and several test environments, each on, off, due or stuck. It
# judges nothing: the state and its why are DevAgent's own, kept by checks/results.sh in .vid/results/speed.txt. GitHub auto alone; run at the top of ViD's repository, and it calls no model.
#   say       the round: `speed <words>` for each state that is not the one said last, kept in .vid/results/speed-said.txt, `<token> TAB <feature> TAB <what was said>`: on and due by the word
#             alone, off by its reason too, stuck by its number of tries and last day. No line of a report, or a DevAgent no longer registered: nothing
#   status    every DevAgent's two features, a line each, `speed: <words>`, and close-chunk-minutes: when it is written (R5), in both GitHub modes
#   again <DevAgent, or - for the unnamed one> "side by side"|"several environments"   a person asks for it once more (R1): one `do` on that DevAgent's board, by checks/tell.sh, its words fixed
#             here with the command on a quoted line. Prints tell.sh's `told` line; a refusal posted nothing
# serves: tickets
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
SF=.vid/results/speed.txt; SD=.vid/results/speed-said.txt; FS='side by side'; FE='several environments'
ref() { echo "ViD speed: refused — $*" >&2; exit 1; }
usage() { echo "usage — sh checks/speed.sh say | status | again <DevAgent|-> \"$FS\"|\"$FE\"" >&2; exit 2; }
W=$(mktemp -d); trap 'rm -rf "${W:?}"' EXIT
# SAYS: words(<who>, <feature>, <state>, <why>, <its environments>), one state in plain words; why(…) and reason(…), DevAgent's own words with its record's terms put plainly
SAYS='function bare(w) { sub(/^none *(—|-+|:)? */, "", w); return w }
  function caps(w) { sub(/^all were taken/, "all test environments were taken", w); if (match(w, /[(]max-environments: [0-9]+[)]/)) w = substr(w, 1, RSTART - 1) "(you allow " substr(w, RSTART + 19, RLENGTH - 20) " on this computer)"; return w }
  function reason(w, f, n) { if (w ~ /^cap([^a-z]|$)/) return (f == SEV && n > 1) ? "you allow no more on this computer" : "you allow one on this computer"; if (w ~ /^memory([^a-z]|$)/) return "this computer has too little memory for more"
    if (w ~ /^needs ./) return substr(w, 7) " must change first"; w = caps(w)
    return w == "it was over before one could start" ? "the run was over before one could start" : w }
  function why(w, st,   x) { if (w ~ /^the record has (no|a number of rows) /) return "its setup is not finished"; if (w ~ /^the record.s shares: /) return "the check of what its test files share did not work"
    if (w ~ /^the record.s line, /) return "the command that runs your tests, your limit of test environments or its last answer changed since the last setup"
    if (sub(/^its reason was not looked at yet: /, "", w)) return "the reason it gave has not been checked yet: " reason(w, "", 1); if (w == "a person asked for it again") return "you asked for it again"
    if (st == "due" && sub(/ changed again after the last try$/, "", w)) return w " changed since this was found impossible"
    if (sub(/^the record says [a-z-]+: */, "", w)) { w = bare(w); if (w ~ /^([0-9]*|files)$/) return "the last setup gave no clear answer" }
    w = caps(w); x = w; if (sub(/^failed *(—|-+|:)? */, "", x)) return x == "" ? "the last setup failed" : x; return w }
  function envs(n) { return n " test environment" (n == 1 ? "" : "s") }
  function day(d,   a) { split(d, a, "-"); return (a[3] + 0) " " MO[a[2] + 0] }
  function words(who, f, st, w, n,   t, d, m) { n = n + 0 > 0 ? n + 0 : 1; split("January February March April May June July August September October November December", MO, " ")
    if (st == "on") { m = w; gsub(/[^0-9]/, "", m); return who " now " (f == SBS ? "runs " m " test files at once" (w ~ /^its own tool/ ? ", by the project\047s own way of running them" : "") : "uses " m " test environments at once") "." }
    if (st == "off") { t = f == SBS ? "runs its test files one after another" : w ~ /^(cap|memory|needs)([^a-z]|$)/ ? "uses " envs(n) : "used one test environment in its last long runs"; return who " " t ". That is right as things stand: " reason(w, f, n) "." }
    if (st == "due") { t = f == SEV ? "uses " envs(n) ". Why not more: " : (w ~ / could not be sorted$/ ? "does not run all its test files side by side yet" : "runs its test files one after another") ". Why: "; return who " " t why(w, st) ". It sets this up again before its next long run; you need do nothing." }
    t = ""; d = ""; if (match(w, /^[0-9]+ tries, last [0-9-]+ — /)) { t = w; sub(/ .*/, "", t); d = w; sub(/^[0-9]+ tries, last /, "", d); sub(/ .*/, "", d); w = substr(w, RLENGTH + 1) }
    return "I could not get " who " to " (f == SBS ? "run its test files side by side" : "use more than " envs(n)) ". It tried " (t == "" ? "several" : t) " times" (d == "" ? "" : ", the last on " day(d)) ", and will not try again by itself. Why, as far as it knows: " why(w, st) ". This costs time only: test runs take longer, and their results are just as safe. It tries again when the command that runs your tests or your limit of test environments changes, or when you tell me: \"try " (f == SBS ? "side by side" : "more test environments") " again" (who == "DevAgent" ? "" : " for " who) "\"." }'
# reg: `<token> TAB <who>` a DevAgent, in the registry's order, the unnamed one alone with none
reg() { devagents > "$W/da"; if [ -s "$W/da" ]; then awk -F'\t' '{ print $2 "\tDevAgent " $1 }' "$W/da"; else printf -- '-\tDevAgent\n'; fi; }
cmd_say() { ! manual && [ -s "$SF" ] || return 0; reg > "$W/reg"; [ -f "$SD" ] || : > "$SD"
  awk -F'\t' -v SBS="$FS" -v SEV="$FE" -v RF="$W/reg" -v OF="$SD" -v SAIDF="$W/said" "$SAYS"'
    function key(st, w) { if (st == "off") return "off " (w ~ /^(cap|memory)([^a-z]|$)/ ? substr(w, 1, 3) : w ~ /^needs / ? w : "-"); if (st == "stuck") { sub(/ — .*/, "", w); return "stuck " w } return st }
    BEGIN { while ((getline l < RF) > 0) { split(l, x, "\t"); WHO[x[1]] = x[2] } while ((getline l < OF) > 0) { split(l, x, "\t"); if (x[1] in WHO) { SAID[x[1] "\t" x[2]] = x[3]; O[++n] = x[1] "\t" x[2] } } }
    ($3 == SBS || $3 == SEV) && ($1 in WHO) { k = $1 "\t" $3; v = key($4, $5); if (!(k in SAID)) O[++n] = k; else if (SAID[k] == v) next; SAID[k] = v; print "speed " words(WHO[$1], $3, $4, $5, $7) }
    END { printf "" > SAIDF; for (i = 1; i <= n; i++) print O[i] "\t" SAID[O[i]] > SAIDF }' "$SF" > "$W/out" || exit 1
  [ ! -s "$W/out" ] || { put "$SD" < "$W/said" && cat "$W/out"; }; }
# a feature that no report has told of has one sentence, whatever the cause
cmd_status() { if ! manual; then reg > "$W/reg"; [ -f "$SF" ] && cp "$SF" "$W/sf" || : > "$W/sf"
    awk -F'\t' -v SBS="$FS" -v SEV="$FE" -v SFF="$W/sf" "$SAYS"'BEGIN { while ((getline l < SFF) > 0) { split(l, x, "\t"); S[x[1] "\t" x[3]] = l } }
      { for (i = 1; i <= 2; i++) { f = i == 1 ? SBS : SEV; if (($1 "\t" f) in S) { split(S[$1 "\t" f], x, "\t"); print "speed: " words($2, f, x[4], x[5], x[7]); continue }
          print "speed: " $2 ", " (i == 1 ? "test files side by side" : "several test environments") ": not known yet." } }' "$W/reg"; fi
  _m=$(skey close-chunk-minutes); [ -z "$_m" ] || echo "speed: a part of a close holds $_m minutes of tests, as written in ViD's settings (close-chunk-minutes:)"; }
cmd_again() { [ $# -eq 2 ] || usage; case $2 in "$FS") _w='run its test files side by side' ;; "$FE") _w='use more test environments at once' ;; *) usage ;; esac
  ! manual || ref 'in GitHub manual there is no DevAgent of ViD'"'"'s to ask'; reg > "$W/reg"; _t=$(awk -F'\t' -v a="$1" 'BEGIN { a = tolower(a); b = a; sub(/^devagent +/, "", b) } { w = tolower($2); sub(/^devagent */, "", w) } a == tolower($1) || a == w { x = $1; exit } b == w || b == tolower($1) || ($1 == "-" && a == "devagent") { y = $1 } END { print (x != "" ? x : y) }' "$W/reg")
  [ -n "$_t" ] || ref "no DevAgent $1 in the registry"
  printf 'Set this DevAgent up again to %s: a person asks for it once more. Run this command in your work folder:\n\n> sh dm.sh speed-again "%s"\n' "$_w" "$2" > "$W/m"
  sh "$HERE/tell.sh" post board "$_t" do --file "$W/m"; }
C=${1:-}; [ $# -eq 0 ] || shift
case $C in say) cmd_say ;; status) cmd_status ;; again) cmd_again "$@" ;; *) usage ;; esac
