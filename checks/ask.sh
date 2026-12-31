#!/bin/sh
# Purpose: the planner's written request for a change to the spec, and what comes back from who writes it (docs/specs/THREE-LAYERS-2-SPEC.md). Ticket mode,
# and only where `spec-writer:` of .vid/tw/settings names another writer than the planner's own conversation. When each call is made: skills/vid-answer/ASKING.md.
#   new <file>      the request kept, `ask <K>`. Its fields, each `<name>: ` at a line's start, its text on to the next one: want, verb (fix, add, stage, incorporate), item (what
#       it answers) always; for (the keys of land.sh draft's --for, commas between), words, because, touches, stays; record, for an incorporation, a path HEAD holds. Exit 1 refused:
#       a field missing or of no name, an item or a key an open request has, something of the plan in want, touches, stays or record
#   open <K>        `ask-folder <K> <folder>`: a folder of its own outside the project: the spec at HEAD, no remote, no plan block, no ticket, no log, no lock. Exit 1 while another is out
#       With `spec-writer: home` (docs/specs/THREE-LAYERS-3-SPEC.md) the request goes out as an issue of the spec's home, S-12, the records saved first: `ask-sent <K> #<n>`, each one at once. Exit 1
#       when nothing was sent, and it stays due; the same call again writes the same issue. Its answers come by github.sh change-list: change.sh read keeps them in .vid/tw/asks/issues
#   run <K>         a command named: run to its end in that folder, its brief on its standard input; `ask-ready <K>`, or `ask-failed <K> <times>`, exit 1
#   take <K> [--plan <block file>] [--plan-md <file>]      the draft brought in: to HEAD, in its place, read where that is due, then land.sh draft's: `draft <n>` and its lines, exit 0. Else, exit 1:
#       `ask-question <K> — …`, `ask-nothing <K> — …`, `ask-failed <K> <times>`, `ask-back <K> — <why>`, or refused, its state as it was; exit 3 `ask-review <K> <folder>`, what is to be read in
#       <folder>/to-read; exit 4 `ask-place <K> <ids or ->[ — <flags>]`. Called again after a stop anywhere, it goes on, and one draft comes of it
#   reviewed <K> <file>      the reading's file, `none` or `finding <ids> | <why>` lines: nothing, or `ask-back <K> — <why>`, exit 1; a finding on a step (its why begins `step:`, or only steps
#       were read) is the planner's to mend: `ask-place <K> <ids> — <why>`, exit 4
#   waits <K> own:<id>       its question is on the owner's list as that one
#   again <K> "<words>"      the words added, with their time, and `ask-due <K> — <want>`
#   here <K>, end <K> "<why>"      it is over. end is refused while the newest answer of what it answers still asks for a change, or where no answer could settle that
#       Of one that is out in the home, again, here and end are refused while a change stands for it (lib.sh standsfor): that change is answered first
#   list [--left]   a line for each thing to do, nothing while the run is paused: ask-due, ask-ready, ask-question, ask-nothing, ask-review, ask-place, ask-stale <K> <n>; of one in the home ask-back <K> — <why>
#       too, and in GitHub manual `ask-out <K> #<n> since <time> — <want>`, nothing to do. --left: `<K> — <want>` for each
#       that is work left, one that is out among them, paused or not. One whose draft landed or was declined is over: its folder and its kept draft go
#   list --out      the K of each that is sent and not answered: its writer is at work; not one that waits to be sent, whose answer or change is
#       there, or a helper's of over an hour, which may have ended with none (round.sh's out_, which sees one still at work)
# Records: .vid/tw/asks/log, `<state> <K> at=<UTC> …`, the newest of a K counting: open out question nothing review place back draft done; .vid/tw/asks/<K>/: request, more, draft/ (the
# writer's, in land.sh's form, with `moved`, what changed of the spec since it was made and was not read), place/ (plan, plan-md, and `at`, what they were given for), reviewed (`whole`,
# `step <row> <step> <8 hex>`), to-read; .vid/tw/asks/laid, what take laid in the tree, only while it does
# Usage: sh checks/ask.sh new <file> | open <K> | run <K> | take <K> [--plan <file>] [--plan-md <file>] | reviewed <K> <file> | waits <K> own:<id> | again <K> "<words>" | here <K> | end <K> "<why>" | list [--left | --out]
# serves: tickets
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
die() { echo "ViD ask: $*" >&2; exit 2; }
ref() { echo "ViD ask: refused — $1" >&2; exit 1; }
usage() { sed -n 's/^# Usage: /usage: /p' "$0" >&2; exit 2; }
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
A=.vid/tw/asks; AL=$A/log; Q=.vid/decide/queue; DR=.vid/decide/drafts; TB=$(printf '\t')
CSPEC='PRD.md GRADING-CHECKLIST.md NOTES.md DECISIONS.md INVENTORY.md STAGES.md ARCHITECTURE.md BASELINE.md DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md'   # change.sh's: what a change may hold
one() { tr '\r\n\t"' "   '" | sed 's/  */ /g; s/^ //; s/ $//'; }
why() { { grep . "$1" || echo 'no reason was given'; } | tail -n 1 | sed 's/^ViD [a-z]*: refused — //; s/^ViD [a-z]*: //' | one; }
# newest <K>: NL its newest line, NS its state. fv <key> [<line>]: a plain field; qv <key> [<line>]: one in quotes
newest() { NL=$(awk -v k="$1" '$2 == k { l = $0 } END { print l }' "$AL" 2>/dev/null) || :; NS=${NL%% *}; }
fv() { printf '%s\n' "${2:-$NL}" | sed 's/ [a-z-]*="[^"]*"//g' | tr ' ' '\n' | sed -n "s/^$1=//p" | head -n 1; }
qv() { printf '%s\n' "${2:-$NL}" | sed -n "s/.* $1=\"\([^\"]*\)\".*/\1/p"; }
lg() { mkdir -p "$A" && printf '%s %s at=%s%s\n' "$1" "$2" "$(now)" "${3:+ $3}" >> "$AL" || die "$AL could not be written"; newest "$2"; }
lastout() { awk -v k="$1" '$1 == "out" && $2 == k { l = $0 } END { print l }' "$AL" 2>/dev/null; }
sentback() { awk -v k="$1" '$1 == "back" && $2 == k { n++ } END { print n + 0 }' "$AL" 2>/dev/null; }
# f_ <K> <field>: a field of the request, its lines joined. keys_ <K>: the item and each key of `for`, one a line. ks: every K
f_() { askf "$1" "$2" | one; }
keys_() { { f_ "$1" item; echo; f_ "$1" for | tr ',' '\n'; echo; } | sed 's/^ *//; s/ *$//' | grep . | awk '!s[$0]++'; }
ks() { sed -n 's/^open \([0-9]*\) .*/\1/p' "$AL" 2>/dev/null | sort -nu; }
req() { case ${1:-} in ''|*[!0-9]*) usage ;; esac; newest "$1"; [ -n "$NL" ] && [ -f "$A/$1/request" ] || ref "there is no request $1"; [ "$NS" != 'done' ] || ref "request $1 is over: $(qv why)"; }
writer() { case $(skey spec-writer) in 'command: '*) echo 'command' ;; home) echo home ;; *) echo helper ;; esac; }
# home_ <K>: its text went out last as an issue of the spec's home: HI its number, HS how often it was sent; else 1. free_ <K>: no change stands for it, or refused. disp_ <K>: it settles a disputed criterion
home_() { HI=''; HS=''; HL=$(lastout "$1"); case $HL in *' writer=home '*) HI=$(fv issue "$HL"); HS=$(fv sent "$HL") ;; *) return 1 ;; esac; }
free_() { ! home_ "$1" || { BC=$(standsfor "$HI"); [ -z "$BC" ] || ref "a change stands for request $1: answer change #$BC first"; }; }
disp_() { for k in $(f_ "$1" for | tr ',' ' '); do case $k in question:*) d=${k#question:}; [ ! -f "$Q/dispute/${d%%:*}-${d#*:}" ] || return 0 ;; esac; done; return 1; }
DISPW='a disputed criterion is settled by a draft alone: the owner'"'"'s answer as its A- row, though the words stand already'
# fold <K>: FD the folder it is out in, when it is there and was made for it
fold() { FD=$(qv folder "$(lastout "$1")"); [ -n "$FD" ] && [ "$(cat "$FD/.vid/spec-folder" 2>/dev/null)" = "asked: $1" ] || { FD=''; return 1; }; }
nofold() { ! fold "$1" || rm -rf "${FD:?}"; }
over() { nofold "$1"; rm -rf "${A:?}/${1:?}/draft" "${A:?}/${1:?}/place" "${A:?}/${1:?}/to-read" "${A:?}/${1:?}/answer" "${A:?}/${1:?}/reviewed"; lg 'done' "$1" "why=\"$2\""; }
hold() { lock_take .vid/ask.lock "${1:-60}" || return 1; trap 'lock_free .vid/ask.lock; rm -rf "${T:?}"' EXIT; sigend; }
held() { hold || ref 'another call works on a request'; }
quiet() { ( landing_recover ) > "$T/lr" 2>&1 || ref "a landing was stopped and could not be rolled back: $(why "$T/lr")"; [ ! -d .vid/landing ] || ref 'a landing runs: try again after it'; }
paused() { case $(sed -n 's/^run:[[:space:]]*//p' .vid/RUN-STATE.md 2>/dev/null | head -n 1) in 'stopped owner asked to hold after stage '*) return 1 ;; stopped*) return 0 ;; esac; return 1; }
back() { lg back "$1" "why=\"$2\""; echo "ask-back $1 — $2$([ "$(sentback "$1")" != 2 ] || echo ' · the second time: propose to the owner that it is written here')"; }
failed() { lg back "$1" "why=\"$2\""; echo "ask-failed $1 $(sentback "$1")"; }

# --- new, waits, again, here, end -------------------------------------------------------------------------------------------------------
cmd_new() { [ $# -eq 1 ] && [ -s "$1" ] || usage; grep -q '^mode:[[:space:]]*tickets' .vid/RUN-STATE.md || ref 'a request is ticket mode'"'"'s'; [ -n "$(skey spec-writer)" ] || ref 'no other writer is named (spec-writer:): the change is written here'
  held; settle; K=$(($(ls "$A" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -n 1 | grep . || echo 0) + 1)); mkdir -p "$A/$K" || die "$A could not be written"; touch "$AL"; tr -d '\r' < "$1" > "$T/rq"; no() { rm -rf "${A:?}/${K:?}"; ref "$1"; }
  w=$(awk 'match($0, /^(want|verb|item|for|words|because|touches|stays|record):/) { k = substr($0, 1, RLENGTH - 1); if (S[k]++) { print k ": is there twice"; exit } next } k == "" && NF { print "its first line names no field"; exit }' "$T/rq"); [ -z "$w" ] || no "$w"; put "$A/$K/request" < "$T/rq" || die 'the request could not be written'
  [ -n "$(f_ $K want)" ] || no 'it has no want:'; case $(f_ $K verb) in fix|add|stage|incorporate) ;; *) no "its verb: is fix, add, stage or incorporate, not '$(f_ $K verb)'" ;; esac; [ -n "$(f_ $K item)" ] || no 'it has no item:, what it answers'
  r=$(f_ $K record); case $(f_ $K verb) in incorporate) r=${r%@*}; [ -n "$r" ] || no 'an incorporation names its record:, a path of the spec at HEAD'; case $r in *://*) no "its record $r is a link, which the folder does not hold: it is taken in here" ;; esac; git cat-file -e "HEAD:$r" 2>/dev/null || no "its record $r is not in the spec at HEAD: commit it first" ;; *) [ -z "$r" ] || no 'record: is an incorporation'"'"'s' ;; esac
  # nothing of the plan where the writer reads what the spec must say: a block's lines, a ticket, a step by its word, or by a name the spec itself does not use
  plan_block | awk '/^[ \t]*step[ \t]/ { print $2 }' > "$T/st"; for k in want touches stays record; do printf '%s %s\n' "$k" "$(f_ $K "$k")"; done > "$T/fs"; git grep -hoE 'S[0-9]+' HEAD -- PRD.md INVENTORY.md design 2>/dev/null | sort -u > "$T/sc"
  w=$(awk -v ST="$T/st" -v SC="$T/sc" 'BEGIN { while ((getline l < ST) > 0) P[l] = 1; while ((getline l < SC) > 0) delete P[l] } { k = $1; $1 = ""; t = $0; x = ""; if (t ~ /```vid-plan|[|] *(rows|builds-on|lane):/) x = "the plan'"'"'s block"; else if (match(t, /[Tt]icket #?[0-9]+|#[0-9]+/) || match(t, /[Ss]tep S[0-9]+/)) x = substr(t, RSTART, RLENGTH)
      else { n = split(t, a, /[^A-Za-z0-9_-]+/); for (i = 1; i <= n; i++) if (a[i] in P) x = a[i] } if (x != "") { print k ": names " x; exit } }' "$T/fs"); [ -z "$w" ] || no "its $w: nothing of the plan is in a request, but in item, for, words and because"
  keys_ $K | tr 'A-Z' 'a-z' > "$T/k"; for o in $(ks); do newest "$o"; [ "$NS" != 'done' ] || continue; x=$(keys_ "$o" | tr 'A-Z' 'a-z' | grep -xF -f "$T/k" | head -n 1); [ -z "$x" ] || no "request $o answers $x already: more words for it go by again $o"; done
  lg open "$K"; echo "ask $K"; }
cmd_waits() { [ $# -eq 2 ] || usage; held; req "$1"; [ "$NS" = question ] || ref "request $1 waits for no answer: it is $NS"; case $2 in own:?*) ;; *) usage ;; esac; awk -F'\t' -v i="${2#own:}" '$1 == i { f = 1 } END { exit !f }' "$Q/own" 2>/dev/null || ref "$2 is no question of the owner's list"
  lg question "$1" "own=${2#own:} words=\"$(qv words)\""; }
cmd_again() { [ $# -eq 2 ] && [ -n "$(printf %s "$2" | tr -d ' \t\n')" ] || usage; held; req "$1"; free_ "$1"; unlay; req "$1"; { [ ! -f "$A/$1/more" ] || cat "$A/$1/more"; echo "said $(now):"; printf '%s\n' "$2"; } > "$T/m"; put "$A/$1/more" < "$T/m" || die 'the words could not be written'; nofold "$1"; lg open "$1"; echo "ask-due $1 — $(f_ "$1" want)"; }
cmd_here() { [ $# -eq 1 ] || usage; held; req "$1"; free_ "$1"; unlay; nofold "$1"; lg 'done' "$1" 'why="written here"'; }   # its kept draft stays, to be read
# asks_ <key>: why the item still asks for a change, or that no answer could settle it; nothing where it is settled, or is the owner's own words
asks_() { for _f in $(grep -lxF -- "$1" "$DR"/*/for 2>/dev/null); do _f=${_f%/for}; if [ -f "$_f/landed" ] || [ -f "$_f/declined" ]; then return 0; fi; done; case $1 in *' '*) return 0 ;; esac
  _v=$(awk -F'\t' -v k="$1" '$2 == k { v = $3; f = 1 } END { if (f) print "=" v }' "$Q/answers" 2>/dev/null)
  case $_v in =no|=known|=keep|=none|'=act none'|'=later '*|'=same '*|=sent-back|=a|=c) ;; =stands) ! grep -qxF -- "$1" "$Q/doors" 2>/dev/null || echo "$1 was answered stands, and the other text gives way" ;; =|=-|=there|=answer) echo "$1 was answered in words no other answer replaces" ;;
    '') echo "$1 has no answer that settles it" ;; *) echo "$1 was answered ${_v#=}, which asks for a change" ;; esac; }
cmd_end() { [ $# -eq 2 ] && [ -n "$2" ] || usage; held; req "$1"; free_ "$1"; keys_ "$1" > "$T/k"; while IFS= read -r k; do w=$(asks_ "$k"); [ -z "$w" ] || ref "$w: again $1 \"<words>\", or here $1"; done < "$T/k"; unlay; over "$1" "$(printf %s "$2" | one)"; }

# --- the folder, and the command --------------------------------------------------------------------------------------------------------
# sendhome <K>: the request in the spec's home. The records are saved first: an issue whose request no saved record holds is closed as nobody's, and it names what the home's main
# holds. Found there by its number or its request: line, it is written again, so a stop before the log's line makes no second one
sendhome() { home_ "$1" || :; T0=$(sed -n "s/^open $1 at=\([^ ]*\).*/\1/p" "$AL" | head -n 1); HD=$(git rev-parse HEAD) || ref 'no commit at HEAD'; S=$(($(awk -v k="$1" '$1 == "out" && $2 == k && / writer=home / && match($0, / sent=[0-9]+/) { n = substr($0, RSTART + 6, RLENGTH - 6) + 0; if (n > m) m = n } END { print m + 0 }' "$AL") + 1))
  { echo "vid: wanted — $(f_ "$1" want | awk 'length($0) > 180 { $0 = substr($0, 1, 180); sub(/ [^ ]*$/, " …") } { print }')"; echo "spec-contract: $SPECCONTRACT"; echo "request: $1 $T0"; echo "sent: $S"; echo "at: $HD"; echo; cat "$A/$1/request"; [ ! -f "$A/$1/more" ] || cat "$A/$1/more"
    echo; echo "In a folder of the spec, /vid:vid-fix $(skey spec-home) shows this request. Where it does not, the ViD plugin is older than this message: update it."; } > "$T/issue"
  [ "$(tr -d '\200-\277' < "$T/issue" | wc -c)" -le 60000 ] || ref "the text of request $1 is over 60,000 characters, more than GitHub takes: say it shorter, in a new one (end or here this one)"
  sh "$HERE/github.sh" state-save > "$T/ss" 2>&1 || ref "request $1 was not sent, and stays to be sent: the records could not be saved: $(why "$T/ss")"
  sh "$HERE/github.sh" ask-put "$T/issue" $HI > "$T/ap" 2> "$T/e" || ref "request $1 was not sent, and stays to be sent: $(why "$T/e")"; read -r I S << EOF || :
$(sed -n 's/^asked #//p' "$T/ap")
EOF
  [ -n "$I" ] || ref "request $1: GitHub named no issue; open it again"
  nofold "$1"; lg out "$1" "session=${CLAUDE_CODE_SESSION_ID:-none} writer=home issue=$I sent=$S"; echo "ask-sent $1 #$I"; }
cmd_open() { [ $# -eq 1 ] || usage; held; quiet; settle; req "$1"; K=$1; if [ "$NS" = out ] && home_ "$K"; then echo "ask-sent $K #$HI"; exit 0; fi; case $NS in open|back) ;; out) ! fold "$K" || [ ! -s "$FD/.vid/asked/answer" ] || ref "the answer to request $K is there: take $K" ;; *) ref "request $K is not to be sent: it is $NS" ;; esac
  WR=$(writer); [ "$NS" != out ] || WR=$(fv writer); [ "$WR" != home ] || { sendhome "$K"; exit 0; }
  for o in $(ks); do [ "$o" != "$K" ] || continue; newest "$o"; [ "$NS" != out ] || home_ "$o" || ref "request $o is worked on: one at a time"; done
  F=$(mktemp -d "${TMPDIR:-/tmp}/vid-ask.XXXXXX") && F=$(cd "$F" && pwd -P) || ref 'no folder could be made'; bad() { rm -rf "${F:?}"; ref "the folder could not be made: $(why "$T/e")"; }
  { git init -q "$F" && git -C "$F" symbolic-ref HEAD refs/heads/main && git -C "$F" config core.longpaths true && git -C "$F" fetch -q --no-tags "$(pwd -P)" HEAD && git -C "$F" reset -q --hard FETCH_HEAD && rm -f "${F:?}/.git/FETCH_HEAD" "${F:?}/.git/ORIG_HEAD"; } > "$T/e" 2>&1 || bad
  for k in core.hooksPath core.filemode user.name user.email vid.login; do v=$(git config --get "$k" || :); [ -z "$v" ] || git -C "$F" config "$k" "$v"; done; mkdir -p "$F/.git/info" && echo '.vid/' >> "$F/.git/info/exclude"
  { mkdir -p "$F/.vid/plan" "$F/.vid/tw" "$F/.vid/asked" && printf 'mode: tickets\n' > "$F/.vid/RUN-STATE.md" && stclosed | sed 's/$/ | the delivery'"'"'s/; s/^/stage-closed /' > "$F/.vid/tw/handed" && printf 'setup-answered key=github-mode value="manual" words="a spec folder" at=%s\n' "$(now)" > "$F/.vid/plan/setup" &&
    cat "$A/$K/request" > "$F/.vid/asked/request" && { [ ! -f "$A/$K/more" ] || cat "$A/$K/more" >> "$F/.vid/asked/request"; } && echo "asked: $K" > "$F/.vid/spec-folder"; } 2> "$T/e" || bad
  nofold "$K"; lg out "$K" "session=${CLAUDE_CODE_SESSION_ID:-none} writer=$WR folder=\"$F\""; echo "ask-folder $K $F"; }
# answered <folder>: AW the word of the answer, AT its text; 1 where there is none in form
answered() { AW=''; AT=''; [ -s "$1/.vid/asked/answer" ] || return 1; tr '\r' ' ' < "$1/.vid/asked/answer" | grep '[^[:space:]]' > "$T/an" || return 1; read -r AW _ < "$T/an"; AT=$(sed '1s/^[[:space:]]*[^[:space:]]*[[:space:]]*//' "$T/an" | one); case $AW in draft) case $AT in ''|*[!0-9]*) return 1 ;; esac ;; question|nothing) [ -n "$AT" ] ;; *) return 1 ;; esac; }
cmd_run() { [ $# -eq 1 ] || usage; req "$1"; K=$1; [ "$NS" = out ] && fold "$K" || ref "request $K has no folder to work in: open $K first"; F=$FD; C=$(skey spec-writer); case $C in 'command: '*) C=${C#command: } ;; *) ref 'the setting names no command (spec-writer: command: <a shell line>)' ;; esac; [ "$(fv writer)" = 'command' ] || ref "request $K was sent to a helper: open $K again, for the command"
  P=${VID_PLUGIN:-$HERE/..}; P=$(cd "$P" 2>/dev/null && pwd -P) && [ -f "$P/skills/vid-connect/SPEC-FOLDER.md" ] || ref 'the plugin'"'"'s folder is not known: give it as VID_PLUGIN'
  { echo "Your folder: $F"; echo "ViD's plugin: $P"; echo; awk '/^## / { s = ($0 ~ /^## Asked by the delivery/) } s' "$P/skills/vid-connect/SPEC-FOLDER.md"; } > "$T/brief"
  R=0; ( for v in $(env | sed -n 's/^\(VID_[A-Za-z0-9_]*\)=.*/\1/p') CLAUDE_CODE_SESSION_ID CLAUDECODE CLAUDE_CODE_ENTRYPOINT CLAUDE_PROJECT_DIR CLAUDE_PLUGIN_ROOT; do unset "$v"; done; VID_PLUGIN=$P; export VID_PLUGIN; cd "$F" && exec sh -c "$C" ) < "$T/brief" > "$T/co" 2>&1 || R=$?
  tail -n 20 "$T/co" >&2; newest "$K"; [ "$NS" = out ] && [ "$(qv folder)" = "$F" ] || ref "request $K moved on while the command worked: its answer does not count"
  if answered "$F"; then echo "ask-ready $K"; exit 0; fi; hold 600 || ref 'another call works on a request'; failed "$K" "the command ended (exit $R) with no answer: $(tail -n 1 "$T/co" | one | cut -c1-300)"; exit 1; }

# --- take -------------------------------------------------------------------------------------------------------------------------------
# lay <from> <path>: a file of the change in the tree, by one rename. unlay: what a take laid put back, by its list: a path that no longer holds what was laid is
# left alone; and a draft land.sh had made of it before the stop is this request's
lay() { mkdir -p "$(dirname "$2")" && cp "$1" .vid/.ask.laying && mvr .vid/.ask.laying "$2"; }
unlay() { [ -f "$A/laid" ] || return 0; read -r _ lk lb lh < "$A/laid"; lx=''; if [ -f "$A/$lk/draft/review" ]; then for _d in $(ls "$DR" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ "$_d" -gt "$lb" ] && [ "$(cat "$DR/$_d/base")" = "$lh" ] && cmp -s "$DR/$_d/review" "$A/$lk/draft/review" && [ "$(one < "$DR/$_d/why")" = "$(one < "$A/$lk/draft/why")" ] && lx=$_d; done; fi
  sed 1d "$A/laid" > "$T/ld"; while IFS="$TB" read -r _h _p; do if [ "$_h" = - ]; then [ ! -e "$_p" ] || continue; else [ -f "$_p" ] && [ "$(git hash-object --no-filters -- "$_p")" = "$_h" ] || continue; fi
    if git cat-file -e "HEAD:$_p" 2>/dev/null; then git checkout -q HEAD -- "$_p" || ref "$_p could not be put back as HEAD holds it"; else rm -f -- "${_p:?}"; fi; done < "$T/ld"
  if [ -n "$lx" ]; then lp=$(mine "$lk"); [ "$lp" = "$lx" ] || { [ -z "$lp" ] || echo "$lx" > "$DR/$lp/replaced"; lg draft "$lk" "n=$lx"; }; fi; rm -f "${A:?}/laid"; }
# wait_ <n>: the draft still waits for its answer. mine <K>: its newest draft, when it does. stale <n>: it does, and HEAD moved under it
wait_() { [ -f "$DR/$1/base" ] && [ ! -f "$DR/$1/landed" ] && [ ! -f "$DR/$1/declined" ] && [ ! -f "$DR/$1/replaced" ]; }
mine() { _n=$(awk -v k="$1" '$1 == "draft" && $2 == k { l = $4 } END { sub(/^n=/, "", l); print l }' "$AL" 2>/dev/null); [ -z "$_n" ] || ! wait_ "$_n" || echo "$_n"; }
stale() { wait_ "$1" && grep -q '^stale' "$DR/$1/state" 2>/dev/null; }
# settle: each request whose draft landed, was declined, or was drafted over by another than its own, is over; but the one a take stopped midway laid, whose newest draft unlay tells
# One in the home is over with a draft that carries its number, `request`: change.sh placed it for the landing, or declined it with the change
settle() { for _k in $(ks); do newest "$_k"; [ "$NS" != 'done' ] && home_ "$_k" || continue; for _f in $(grep -lx "$_k" "$DR"/*/request 2>/dev/null); do _f=${_f%/request}; if [ -f "$_f/landed" ]; then over "$_k" landed; break; elif [ -f "$_f/declined" ]; then over "$_k" declined; break; fi; done; done
  _lk=$(sed -n '1s/^laid \([0-9]*\) .*/\1/p' "$A/laid" 2>/dev/null); for _k in $(ks); do newest "$_k"; [ "$NS" = draft ] && [ "$_k" != "$_lk" ] || continue; _n=$(fv n); if [ -f "$DR/$_n/landed" ]; then over "$_k" landed; elif [ -f "$DR/$_n/declined" ]; then over "$_k" declined; elif [ -f "$DR/$_n/replaced" ]; then over "$_k" "drafted again as $(cat "$DR/$_n/replaced")"; fi; done; }
# heard: each one out in the home, as the last read of the home holds it, in the text sent last: its newest answer that is no change, S-13, or its issue closed by somebody. Not while a change stands for it.
# First each one the records hold as not sent, whose issue is there with a count they do not know: they were saved before the post and restored since, or the call ended there. It is out
heard() { [ -s "$A/issues" ] || return 0; sed -n 's/^in-charge \([^ ]*\) .*/\1/p' .vid/tw/in-charge > "$T/hw" 2>/dev/null || :
  awk -F'\t' 'FILENAME == ARGV[1] { L[tolower($1)] = 1; next } FILENAME == ARGV[2] { split($0, a, " "); k = a[2]; S[k] = a[1]; if (a[1] == "open" && !(k in B)) B[k] = substr(a[3], 4); if (a[1] == "out" && match($0, / sent=[0-9]+/) && substr($0, RSTART + 6, RLENGTH - 6) + 0 > M[k]) M[k] = substr($0, RSTART + 6, RLENGTH - 6) + 0; next }
    $1 == "wanted" { h = ($4 == "open" && (tolower($3) in L)); k = "" } $1 == "wbody" && h { split($3, a, " "); if ($3 ~ /^[ \t]*$/) h = 0; else if (a[1] == "request:" && S[a[2]] == "open" && B[a[2]] == a[3]) k = a[2]; else if (a[1] == "sent:" && k != "" && a[2] ~ /^[0-9]+$/ && a[2] + 0 > M[k]) print k, $2, a[2] }' "$T/hw" "$AL" "$A/issues" > "$T/lost"
  while read -r _k _i _s; do lg out "$_k" "session=- writer=home issue=$_i sent=$_s"; done < "$T/lost"
  for _k in $(ks); do newest "$_k"; [ "$NS" = out ] && home_ "$_k" && [ -z "$(standsfor "$HI")" ] || continue
    _w=$(awk -F'\t' -v n="$HI" -v s="$HS" '$2 != n { next } $1 == "wanted" { c = ($4 == "closed"); g = ($3 == "-") } $1 == "wbody" && !b { if ($3 ~ /^[ \t]*$/) b = 1; else if ($3 == "sent: " s) k = 1 }
      $1 == "wsay" { m = split($6, l, "\001"); if (l[1] !~ /^vid: answer (question|nothing) — ./) next; for (i = 2; i <= m; i++) if (l[i] == "to: " s) { a = l[1]; sub(/^vid: answer /, "", a) } } END { if (g || (k && a == "" && c)) print "closed"; else if (k && a != "") print a }' "$A/issues" | one); _x=${_w#* — }
    case $_w in closed) lg back "$_k" 'why="it was closed on GitHub"' ;; 'question '*) lg question "$_k" "words=\"$_x\"" ;; 'nothing '*) if disp_ "$_k"; then lg back "$_k" "why=\"$DISPW\""; else lg nothing "$_k" "words=\"$_x\""; fi ;; esac; done; }
# copy_ <K> <draft folder>: the writer's draft into the records, what a change may hold alone; 1 with WHY
copy_() { WHY=''; X=$2; N=$A/$1/.new; rm -rf "${A:?}/${1:?}/.new"; [ ! -L "$X" ] && [ -f "$X/base" ] && [ -s "$X/review" ] && [ -s "$X/why" ] && [ -f "$X/sets" ] || { WHY='its answer names a draft that is not there whole'; return 1; }
  git merge-base --is-ancestor "$(cat "$X/base")" HEAD 2>/dev/null || { WHY='it stands on a commit that is not the spec'"'"'s: nothing is committed in the folder'; return 1; }
  { ( cd "$X" && find files -print 2>/dev/null ) | sed 's/^/f /'; ( cd "$X" && find design -print 2>/dev/null; cat deleted 2>/dev/null ) | sed 's/^/d /'; } > "$T/pt"
  WHY=$(awk -v S=" $CSPEC " '{ k = substr($0, 1, 1); p = substr($0, 3) } p == "" || p == "files" || p == "design" { next } { if (k == "f") sub(/^files\//, "", p); q = tolower(p) } (p ~ / / || !index(S, " " p " ")) && !(k == "d" && p ~ /^design\/./) { print p " is no file of the spec a change may hold"; exit } q ~ /(^|\/)(\.\.?|\.git[^\/]*)(\/|$)/ { print p " is a name a change may not hold"; exit }' "$T/pt"); [ -z "$WHY" ] || return 1
  for _f in base review why sets map deleted; do [ ! -L "$X/$_f" ] && { [ ! -e "$X/$_f" ] || [ -f "$X/$_f" ]; } || WHY="$_f is no plain file"; done; _f=$(cd "$X" && find files design ! -type f ! -type d -print 2>/dev/null | head -n 1); [ -z "$_f" ] || WHY="$_f is no plain file"; [ -z "$WHY" ] || return 1
  mkdir -p "$N/files" && for _f in base review why sets map deleted; do [ ! -f "$X/$_f" ] || cp "$X/$_f" "$N/" || die 'the draft could not be kept'; done; for _f in files design; do [ ! -d "$X/$_f" ] || cp -R "$X/$_f" "$N/" || die 'the draft could not be kept'; done
  rm -rf "${A:?}/${1:?}/draft" "${A:?}/${1:?}/place" "${A:?}/${1:?}/reviewed" "${A:?}/${1:?}/to-read" "${A:?}/${1:?}/answer"; mvr "$N" "$A/$1/draft" || die 'the draft could not be kept'; }
# stepped <file of ids> <block>: `<id> <step>` for each, `-` where no step holds it. under <step> <block>: its line and those of the steps it builds on, what the
# reading of a row in it rests on. body <file>: the block's lines, fenced or not
stepped() { awk -v IDS="$1" "$RNG"' BEGIN { while ((getline l < IDS) > 0) { W[l] = "-"; O[++n] = l } } /^[ \t]*step[ \t]/ { m = split($0, f, "|"); s = f[1]; sub(/^[ \t]*step[ \t]+/, "", s); gsub(/[ \t]/, "", s); for (i = 2; i <= m; i++) if (f[i] ~ /^[ \t]*rows:/) { sub(/^[ \t]*rows:/, "", f[i]); c = split(f[i], t, /[ ,\t]+/)
      for (j = 1; j <= c; j++) { if (t[j] == "") continue; q = split(rng(t[j]), e, " "); for (k = 1; k <= q; k++) if (e[k] in W) W[e[k]] = s } } } END { for (i = 1; i <= n; i++) print O[i], W[O[i]] }' "$2"; }
under() { awk -v S="$1" '/^[ \t]*step[ \t]/ { s = $2; sub(/[|].*/, "", s); L[s] = $0; O[++n] = s; m = split($0, f, "|"); for (i = 2; i <= m; i++) if (f[i] ~ /^[ \t]*builds-on:/) { sub(/^[ \t]*builds-on:/, "", f[i]); B[s] = f[i] } } END { W[S] = 1; do { c = 0; for (i = 1; i <= n; i++) if (O[i] in W) { k = split(B[O[i]], b, /[ ,\t]+/); for (j = 1; j <= k; j++) if (b[j] in L && !(b[j] in W)) { W[b[j]] = 1; c = 1 } } } while (c); for (i = 1; i <= n; i++) if (O[i] in W) print L[O[i]] }' "$2"; }
body() { sed -n '/^```vid-plan[[:space:]]*$/,/^```[[:space:]]*$/p' "$1" | sed '1d;$d' > "$T/bb"; if [ -s "$T/bb" ]; then cat "$T/bb"; else cat "$1"; fi; }
# at_: what a place is given for: the new rows, the plan as recorded, PLAN.md at HEAD. One of them moved, and it is asked again: a block is the whole plan, and an older one would take back what was changed since
at_() { echo "rows $(paste -sd ' ' "$T/ids")"; echo "plan $(plan_block | git hash-object --stdin)"; echo "plan-md $(git rev-parse -q --verify HEAD:PLAN.md)"; }
cmd_take() { [ $# -ge 1 ] || usage; K=$1; shift; PF=''; PM=''; while [ $# -ge 2 ]; do case $1 in --plan) PF=$2 ;; --plan-md) PM=$2 ;; *) usage ;; esac; shift 2; done; [ $# -eq 0 ] || usage
  [ -z "$PF" ] || [ -s "$PF" ] || die "no plan block file at $PF"; [ -z "$PM" ] || grep -qs '^```vid-rows' "$PM" || die "no PLAN.md at $PM"; { [ -z "$PF" ] && [ -z "$PM" ]; } || ! manual || ref 'GitHub manual: a change gets no place here; its rows wait for the next planning-analysis'
  # 1. nothing done while a landing runs, or while the tree holds a change of its own; what a take stopped midway laid goes back first
  held; quiet; unlay; settle; req "$K"; git status --porcelain -- $CSPEC PLAN.md design > "$T/gs" 2>/dev/null; [ ! -s "$T/gs" ] || ref "the tree holds a change of the spec that is not committed: $(head -n 1 "$T/gs" | cut -c4-)"
  sh "$HERE/plan.sh" gate > "$T/g" 2>&1 || ref "nothing is drafted now: $(why "$T/g")"
  # 2. what the writer answered, and its draft into the records
  case $NS in open|back) ref "request $K is $([ "$NS" = open ] && echo 'not sent' || echo 'sent back'): there is nothing to take" ;; question) echo "ask-question $K — $(qv words)"; exit 1 ;; nothing) echo "ask-nothing $K — $(qv words)"; exit 1 ;;
    draft) n=$(fv n); stale "$n" || { echo "draft $n"; cat "$DR/$n/count"; exit 0; } ;;
    out) ! home_ "$K" || ref "request $K is out in the spec's home, #$HI: its answer comes from there, and nothing is taken here"; if ! fold "$K" || ! answered "$FD"; then failed "$K" 'its writer ended with no answer'; exit 1; fi
      case $AW in question) lg question "$K" "words=\"$AT\""; echo "ask-question $K — $AT"; exit 1 ;;
        nothing) ! disp_ "$K" || { back "$K" "$DISPW"; exit 1; }
          lg nothing "$K" "words=\"$AT\""; echo "ask-nothing $K — $AT"; exit 1 ;; esac
      copy_ "$K" "$FD/$DR/$AT" || { back "$K" "$WHY"; exit 1; } ;; esac
  X=$A/$K/draft; [ -f "$X/base" ] || { failed "$K" 'its draft is gone from the records'; exit 1; }
  # 3. forward, always; what moved of the spec is kept until it was read
  HD=$(git rev-parse HEAD) || ref 'no commit at HEAD'; sh "$HERE/change.sh" moved "$X" "$HD" > "$T/mv" 2> "$T/e" || ref "what moved could not be read: $(why "$T/e")"; { [ ! -f "$X/moved" ] || cat "$X/moved"; cat "$T/mv"; } | awk 'NF && !s[$0]++' > "$T/mw"; put "$X/moved" < "$T/mw" || die 'the draft could not be written'
  R=0; sh "$HERE/change.sh" forward "$X" "$HD" > "$T/fo" 2> "$T/e" || R=$?; case $R in 0) ;; 3) back "$K" "the spec moved on since, and both changed the same words: $(head -n 5 "$T/fo" | paste -sd ';' - | sed 's/;/; /g' | one | cut -c1-900)"; exit 1 ;; *) ref "it could not be brought to the spec as it is now: $(why "$T/e")" ;; esac
  P=PRD.md; I=INVENTORY.md; [ ! -f "$X/files/$P" ] || P=$X/files/$P; [ ! -f "$X/files/$I" ] || I=$X/files/$I; sh "$HERE/inventory.sh" impact --tickets --detail --base "$HD" --prd "$P" --inventory "$I" --design "$X/design" --deleted "$X/deleted" > "$T/se" 2> "$T/e" || { back "$K" "its rows cannot be read: $(why "$T/e")"; exit 1; }; put "$X/sets" < "$T/se" || die 'the draft could not be written'
  # 4. its place, in GitHub auto: new rows want the block, a limit of an unmet problem its line of PLAN.md
  awk -F'\t' '$1 == "added" && $3 != "transition" { print $2 }' "$X/sets" > "$T/ids"; f_ "$K" for | tr ',' '\n' | sed -n 's/^ *unmet://p' > "$T/um"; L=$A/$K/place; : > "$T/pairs"
  if ! manual; then at_ > "$T/at"; cmp -s "$T/at" "$L/at" || rm -rf "${A:?}/${K:?}/place"; mkdir -p "$L" && put "$L/at" < "$T/at" || die 'the place could not be kept'; [ -z "$PF" ] || body "$PF" | put "$L/plan" || die 'the place could not be kept'; [ -z "$PM" ] || put "$L/plan-md" < "$PM" || die 'the place could not be kept'
    w=''; [ ! -s "$T/ids" ] || [ -s "$L/plan" ] || w=$(paste -sd ' ' "$T/ids"); [ ! -s "$T/um" ] || [ -s "$L/plan-md" ] || w="$w $(paste -sd ' ' "$T/um")"; w=$(echo "$w" | one); [ -z "$w" ] || { lg place "$K" "ids=\"$w\""; echo "ask-place $K $w"; exit 4; }
    [ ! -s "$T/ids" ] || stepped "$T/ids" "$L/plan" | while read -r i s; do printf 'step %s %s %s\n' "$i" "$s" "$(under "$s" "$L/plan" | git hash-object --stdin | cut -c1-8)"; done > "$T/pairs"; fi
  # 5. read by a fresh agent where that is due, once, and again only for what moved or was placed anew since
  RV=$A/$K/reviewed; : > "$T/to"; [ ! -s "$X/moved" ] || sed 's/^/whole: the spec moved: /' "$X/moved" >> "$T/to"; [ "$(fv writer "$(lastout "$K")")" != 'command' ] || grep -qx whole "$RV" 2>/dev/null || echo 'whole: another tool wrote it' >> "$T/to"
  while IFS= read -r l; do grep -qxF -- "$l" "$RV" 2>/dev/null || echo "$l"; done < "$T/pairs" >> "$T/to"
  [ ! -s "$T/to" ] || { put "$A/$K/to-read" < "$T/to" || die 'what is to be read could not be written'; lg review "$K"; echo "ask-review $K $A/$K"; exit 3; }
  # 6. laid in the tree, by a list written first, and drafted
  b=$(ls "$DR" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -n 1); { echo "laid $K ${b:-0} $HD"; [ ! -s "$X/deleted" ] || sed "/^\$/d; s/^/-$TB/" "$X/deleted"; for f in "$X"/files/*; do [ ! -f "$f" ] || printf '%s\t%s\n' "$(git hash-object --no-filters -- "$f")" "${f##*/}"; done
    [ ! -d "$X/design" ] || ( cd "$X" && find design -type f ) | while IFS= read -r p; do printf '%s\t%s\n' "$(git hash-object --no-filters -- "$X/$p")" "$p"; done; [ ! -s "$L/plan-md" ] || printf '%s\t%s\n' "$(git hash-object --no-filters -- "$L/plan-md")" PLAN.md; } > "$T/la"; put "$A/laid" < "$T/la" || die 'the list could not be written'
  sed 1d "$T/la" > "$T/ll"; while IFS="$TB" read -r h p; do case $p in PLAN.md) s=$L/plan-md ;; design/*) s=$X/$p ;; *) s=$X/files/$p ;; esac; if [ "$h" = - ]; then rm -f -- "${p:?}"; else lay "$s" "$p" || { unlay; ref 'the change could not be laid in the tree'; }; fi; done < "$T/ll"
  gone_() { [ "$(git rev-parse HEAD)" != "$HD" ] || [ -d .vid/landing ]; }; ! gone_ || { unlay; ref "a landing came meanwhile: take $K again"; }
  FO=$(f_ "$K" for | tr -d ' '); O=$(mine "$K"); M=''; [ ! -f "$X/map" ] || M=$X/map; Y=''; [ ! -s "$L/plan" ] || Y=$L/plan
  R=0; sh "$HERE/land.sh" draft --review "$X/review" --why "$(cat "$X/why")" ${M:+--map "$M"} ${Y:+--plan "$Y"} ${FO:+--for "$FO"} ${O:+--replaces "$O"} > "$T/do" 2> "$T/de" || R=$?
  n=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/do" | head -n 1); if [ "$R" = 0 ] && [ -n "$n" ] && [ "$(cat "$DR/$n/base")" != "$HD" ]; then rm -rf "${DR:?}/${n:?}"; [ -z "$O" ] || rm -f "${DR:?}/${O:?}/replaced"; unlay; ref "a landing came meanwhile: take $K again"; fi
  if [ "$R" = 0 ] && [ -n "$n" ]; then lg draft "$K" "n=$n"; unlay; cat "$T/do"; [ ! -s "$T/de" ] || cat "$T/de" >&2; exit 0; fi
  unlay; cat "$T/de" >&2; w=$(why "$T/de"); p=$(tr '\n' ' ' < "$T/de" | sed -n 's/^.*check flags the plan: //p; s/^.*the plan block does not hold:;* *//p' | sed 's/; ViD plan: decision .*//; s/; nothing landed.*//' | one | cut -c1-700)
  if [ -n "$p" ] && ! manual; then rm -f "${A:?}/${K:?}/place/plan" "${A:?}/${K:?}/place/plan-md"; w=$(cat "$T/ids" "$T/um" | paste -sd ' ' -); lg place "$K" "ids=\"${w:--}\" why=\"$p\""; echo "ask-place $K ${w:--} — $p"; exit 4; fi
  grep -q '^ViD land: refused — ' "$T/de" && ! grep -qE 'could not be (written|copied|given|made)|the count failed|no scratch copy|No space left' "$T/de" || ref "no draft was made, and it stays to be taken: $w"
  back "$K" "it does not pass the spec's checks: $(printf %s "$w" | cut -c1-900)"; exit 1; }
cmd_reviewed() { [ $# -eq 2 ] && [ -s "$2" ] || usage; held; req "$1"; K=$1; [ "$NS" = review ] && [ -z "$(fv read)" ] && [ -s "$A/$K/to-read" ] || ref "request $K waits for no reading: it is $NS"
  r=$(awk '!NF { next } /^none[ \t]*$/ { z++; next } /^finding [^|]+ \| ./ { f++; next } { b = NR } END { print (b ? "line " b " is out of form" : z && f ? "none with findings" : f ? "findings" : z ? "none" : "it is empty") }' "$2"); case $r in none|findings) ;; *) ref "the reading's file: $r (finding <id>[, <id>…] | <why> lines, or none)" ;; esac
  W=''; ! grep -q '^whole: ' "$A/$K/to-read" || W=1; grep '^finding ' "$2" | sed 's/^finding //' > "$T/fi" || :; rm -f "${A:?}/${K:?}/answer"; : > "$T/fb"; [ -z "$W" ] || grep -v '^[^|]*| *step:' "$T/fi" > "$T/fb" || :
  if [ -s "$T/fb" ]; then back "$K" "a reading of it found: $(paste -sd ';' "$T/fb" | sed 's/;/; /g' | one | cut -c1-900)"; exit 1; fi
  { [ ! -f "$A/$K/reviewed" ] || cat "$A/$K/reviewed"; [ -z "$W" ] || echo whole; grep '^step ' "$A/$K/to-read" | awk -v F="$T/fi" 'BEGIN { while ((getline l < F) > 0) { sub(/ *[|].*/, "", l); n = split(l, a, /[ ,]+/); for (i = 1; i <= n; i++) N[a[i]] = 1 } } !($2 in N)'; } | awk '!s[$0]++' > "$T/rv"; put "$A/$K/reviewed" < "$T/rv" || die 'the reading could not be kept'; [ -z "$W" ] || : > "$A/$K/draft/moved"
  if [ "$r" = none ]; then lg review "$K" read=yes; exit 0; fi
  # every finding is of a step: the block is asked for again, and what the whole's reading found right stays read
  rm -f "${A:?}/${K:?}/place/plan"; w=$(sed 's/ *|.*//' "$T/fi" | tr -d ' ' | tr ',' '\n' | awk '!s[$0]++' | paste -sd ' ' -); p=$(sed 's/^[^|]*| *//; s/^step: *//' "$T/fi" | paste -sd ';' - | sed 's/;/; /g' | one | cut -c1-700); lg place "$K" "ids=\"$w\" why=\"$p\""; echo "ask-place $K $w — $p"; exit 4; }

# --- list -------------------------------------------------------------------------------------------------------------------------------
# old_: the newest line, NL, is over an hour old
old_() { { printf 'a\t%s\n' "$(fv at)"; printf 'b\t%s\n' "$(now)"; } | epochs | awk -F'\t' '$1 == "a" { a = $NF } $1 == "b" { b = $NF } END { exit !(b - a > 3600) }'; }
cmd_list() { LF=''; case ${1:-} in '') [ $# -eq 0 ] || usage ;; --left) LF=1 ;; --out) LF=out ;; *) usage ;; esac; [ -s "$AL" ] || return 0; [ -n "$LF" ] || ! paused || return 0; if hold 0; then settle; heard; lock_free .vid/ask.lock; fi; OUT=''; DUE=''; WH=''; [ "$(writer)" != home ] || WH=1; for K in $(ks); do newest "$K"; [ "$NS" != out ] || home_ "$K" || OUT=$K; done
  if [ "$LF" = out ]; then for K in $(ks); do newest "$K"; [ "$NS" = out ] || continue
      if home_ "$K"; then [ -z "$(standsfor "$HI")" ] || continue; else fold "$K" && [ ! -s "$FD/.vid/asked/answer" ] && [ "$(fv session)" = "${CLAUDE_CODE_SESSION_ID:-none}" ] && { [ "$(fv writer)" = 'command' ] || ! old_; } || continue; fi; echo "$K"; done; return 0; fi
  for K in $(ks); do newest "$K"; w=$(f_ "$K" want); l=''; case $NS in open|back) if [ "$NS" = back ] && home_ "$K"; then l=left; [ -n "$(standsfor "$HI")" ] || l="ask-back $K — $(qv why)"; elif [ -n "$WH" ]; then l="ask-due $K — $w"; elif [ -z "$OUT$DUE" ]; then DUE=$K; l="ask-due $K — $w"; else l=left; fi ;;
      out) l=left; if home_ "$K"; then if manual && [ -z "$(standsfor "$HI")" ]; then l="ask-out $K #$HI since $(fv at) — $w"; fi; elif fold "$K" && [ -s "$FD/.vid/asked/answer" ]; then l="ask-ready $K"; elif [ -z "$FD" ] || [ "$(fv session)" != "${CLAUDE_CODE_SESSION_ID:-none}" ]; then l="ask-due $K — $w"
        elif old_; then l="ask-due $K — $w · since $(fv at)"; fi ;;
      question|nothing) if home_ "$K" && [ -n "$(standsfor "$HI")" ]; then l=left; elif [ "$NS" = nothing ]; then l="ask-nothing $K — $(qv words)"; else i=$(fv own); if [ -z "$i" ]; then l="ask-question $K — $(qv words)"; else x=$(awk -F'\t' -v k="own:$i" '$2 == k { f = 1; w = $4 } END { if (f) print "=" w }' "$Q/answers" 2>/dev/null); [ -z "$x" ] || l="ask-due $K — $w · own:$i is answered: ${x#=}"; fi; fi ;;
      review) if [ -n "$(fv read)" ]; then l="ask-ready $K"; else l="ask-review $K $A/$K"; fi ;; place) l="ask-place $K $(qv ids)"; x=$(qv why); [ -z "$x" ] || l="$l — $x" ;;
      draft) if stale "$(fv n)"; then l="ask-stale $K $(fv n)"; elif [ ! -f "$DR/$(fv n)/asked" ]; then l="ask-ready $K"; fi ;; esac; [ -n "$l" ] || continue; if [ -n "$LF" ]; then echo "$K — $w"; elif [ "$l" != left ]; then printf '%s\n' "$l"; fi; done; }

CMD=${1:-}; [ $# -eq 0 ] || shift
[ -f .vid/RUN-STATE.md ] && [ ! -f .vid/spec-folder ] || ref 'it is run at the top of the delivery'"'"'s own folder'
case $CMD in
  new) cmd_new "$@" ;; open) cmd_open "$@" ;; run) cmd_run "$@" ;; take) cmd_take "$@" ;; reviewed) cmd_reviewed "$@" ;; waits) cmd_waits "$@" ;; again) cmd_again "$@" ;; here) cmd_here "$@" ;; end) cmd_end "$@" ;; list) cmd_list "$@" ;;
  *) usage ;;
esac
