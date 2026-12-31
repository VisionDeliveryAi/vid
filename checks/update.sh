#!/bin/sh
# Purpose: ViD's look for a new stable version of itself, and its install, once a day at most and only on the person's yes (docs/specs/SELF-UPDATE-SPEC.md).
# Run as the plugin's own copy, sh "${CLAUDE_PLUGIN_ROOT}/checks/update.sh"; a project's copy refuses. It prints lines that begin `update:`, or nothing (newest: a
# folder; question: its words), and never fails its caller: exit 0 whatever happens, but for wrong use, 2.
#   look            with no answer, `update: ask`, once in each clock hour until `question` was run, and only in a conversation, which then puts the question; with a yes, from 10:00 Central European time, once a day for a project, the look: the tags
#                   published at plugin.json's repository:, a new stable version (its last number 0) installed by the tool's own commands, a hotfix said once
#   look again      the look a Codex sandbox refused, run outside it with the person's permission: past the day's mark, once a day, on a yes alone
#   question        the question's words, as they are said, and the mark that they were fetched, put/ (docs/specs/UPDATE-QUESTION-SPEC.md); with an answer on record, that
#   on|off "<words>"   the person's answer, for this computer, with their words
#   now             the look and the install at once, whatever the hour or the answer
#   status          this conversation's version, the installed ones, the answer, the last look
#   newest          the folder of the installed version, when every install that applies here has it and it is newer than this one
# The installs that apply here: the person's, and this project's own (local, project), all from this script's marketplace; the lowest is the installed version. A
# conversation loads one of them by an order Claude Code documents nowhere, so all are brought to the new version, and only its list, read again, says that they are.
# The tool's own commands run through CLD: `claude` on the PATH, else the file CLAUDE_CODE_EXECPATH names (the desktop app's own copy), else none: then each new
# stable version is said once, with what a person types (docs/specs/AUTO-START-SPEC.md, R6). ViD never signs in.
# Held, so nothing is installed by itself: a marketplace at a branch, tag or commit, or an install at a hotfix. In Codex and from a local folder nothing is installed.
# The answer and what was said are kept in ${XDG_CONFIG_HOME:-$HOME/.config}/vid/update: answer, asked/<date>-<hour>/, put/, day/<date>/<project>/, said/, last.
# In a Codex whose sandbox closes that folder, all but the answer goes to ${TMPDIR:-/tmp}/vid-update-<user id>/ instead (docs/specs/CODEX-REPAIRS-SPEC.md, R1): put/, asked/
# and said/ count from either folder, for every run; day/ only in the one this run writes in, in the temporary one a mark for the computer.
# Under the self-test (CHECKS set) it does nothing, unless the case brings its own stand-ins: VID_UPDATE_TEST.
# Usage: sh update.sh look [again] | question | now | status | newest | on "<words>" | off "<words>"
# serves: both
set -u
usage() { sed -n 's/^# Usage: /usage: /p' "$0" >&2; exit 2; }
CMD=${1:-}; AGAIN=''; [ "$*" != 'look again' ] || { AGAIN=1; set -- look; }
case $CMD in look|question|now|status|newest) [ $# = 1 ] || usage ;; on|off) [ $# = 2 ] && [ -n "$(printf %s "$2" | tr -d '[:space:]')" ] || usage ;; *) usage ;; esac
HERE=$(cd "$(dirname "$0")" && pwd -P); ROOT=${HERE%/*}; TAB=$(printf '\t')
[ -f "$ROOT/.claude-plugin/plugin.json" ] || { echo "update: this is a project's copy: run the plugin's own, sh \"\${CLAUDE_PLUGIN_ROOT}/checks/update.sh\"" >&2; exit 2; }
[ -z "${CHECKS:-}" ] || [ -n "${VID_UPDATE_TEST:-}" ] || exit 0
say() { echo "update: $*"; }
U=${XDG_CONFIG_HOME:-${HOME:-}/.config}/vid/update; ANS=$(head -n 1 "$U/answer" 2>/dev/null || :); A=${ANS%%"$TAB"*}
# UT, the temporary folder; M, where this run's marks go: U, or UT where Codex's sandbox closes U, tried, as its rights need not show it (SHUT); another user's UT is no place
UT=${TMPDIR:-/tmp}; UT=${UT%/}/vid-update-$(id -u); M=$U; SHUT=''
place() { [ -n "${CODEX_THREAD_ID:-}" ] && [ -z "${CLAUDECODE:-}" ] || return 0; if mkdir -p "$U" 2>/dev/null && mkdir "$U/try.$$" 2>/dev/null; then rmdir "$U/try.$$"; return 0; fi
  SHUT=1; M=/dev/null; mkdir -m 700 "$UT" 2>/dev/null || :; [ ! -d "$UT" ] || [ -L "$UT" ] || [ ! -O "$UT" ] || M=$UT; }
# the project: the nearest folder at or above this one that holds .git, else this one; found with no process, so a look that is not due costs a file test, an id and a date
P=$PWD; while [ ! -e "$P/.git" ] && [ -n "$P" ]; do P=${P%/*}; done; [ -n "$P" ] || P=$PWD
if [ "$CMD" = look ]; then
  N=$(TZ=CET-1CEST,M3.5.0,M10.5.0/3 date '+%Y-%m-%d %H'); D=${N% *}
  if [ -z "$A" ]; then [ -n "${CLAUDECODE:-}${CODEX_THREAD_ID:-}" ] || exit 0   # typed in a terminal, no conversation is there to put the question: it stays open
    [ -z "$AGAIN" ] || exit 0; H=asked/$D-${N#* }; for d in "$U" "$UT"; do [ ! -d "$d/put" ] && [ ! -d "$d/$H" ] || exit 0; done; place; C=$M/$H
    mkdir -p "$M/asked" 2>/dev/null && mkdir "$C" 2>/dev/null || exit 0   # the hour claimed: of several here, one says it
    for d in "$M"/asked/*; do [ "$d" = "$C" ] || rmdir "$d" 2>/dev/null || :; done
    say 'ask — run the vid-update skill now: ViD has not yet asked whether it may update itself on this computer'; exit 0; fi
  [ "$A" = on ] || exit 0
  case ${N#* } in 0*) exit 0 ;; esac
  C=$U/day/$D${ROOT%/*}$P; K=looked; [ -n "$AGAIN" ] || [ ! -d "$C/looked" ] || [ -n "${CODEX_THREAD_ID:-}" ] || exit 0
  place; [ -z "$AGAIN$SHUT" ] || C=$M/day/$D; [ -z "$AGAIN" ] || K=again
  mkdir -p "$C" 2>/dev/null && mkdir "$C/$K" 2>/dev/null || exit 0   # claimed: of several here, one looks
  for d in "$M"/day/*; do [ "$d" = "$M/day/$D" ] || rm -rf "$d"; done
fi
case $CMD in question|now) place ;; esac
case $CMD in on|off) { mkdir -p "$U" && printf '%s\t%s\t%s\n' "$CMD" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(printf %s "$2" | tr '\n\t' '  ')" > "$U/answer.$$" && mv -f "$U/answer.$$" "$U/answer"; } 2>/dev/null || { say "the answer could not be written in $U"; exit 0; }
  if [ "$CMD" = on ]; then say 'on: ViD updates itself on this computer'; else say 'off: ViD does not update itself on this computer'; fi; exit 0 ;; esac
W=$(mktemp -d) || exit 0; trap 'rm -rf "$W"' EXIT
NETN=update; NET_D=''; . "$HERE/lib.sh"; . "$HERE/net.sh"; net_say() { :; }; NET_R1=1; NET_D=$W
V=$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$ROOT/.claude-plugin/plugin.json" | head -n 1)
REPO=$(sed -n 's/^[[:space:]]*"repository":[[:space:]]*"\([^"]*\)".*/\1/p' "$ROOT/.claude-plugin/plugin.json" | head -n 1)
# KIND: claude, an install of Claude Code's; codex; folder, a local one. MP: the marketplace, from this script's path, cache/<marketplace>/vid/<version>/
R1=${ROOT%/*}; R2=${R1%/*}; R3=${R2%/*}; KIND=folder; MP=vid; if [ "${R3##*/}" = cache ] && [ "${R1##*/}" = vid ]; then KIND=claude; MP=${R2##*/}; fi
case $ROOT/ in "$(cd "${CODEX_HOME:-${HOME:-}/.codex}" 2>/dev/null && pwd -P || echo /-)"/*) KIND=codex ;; *) [ -n "${CLAUDECODE:-}" ] || [ -z "${CODEX_THREAD_ID:-}" ] || KIND=codex ;; esac
if [ "$CMD" = question ]; then case $A in on|off) say "answered already: $A"; exit 0 ;; esac
  # the words stand here alone; the mark only once they are printed, asked/ with it for a version that knows no put/
  c='`/vid:vid-update` changes'; [ "$KIND" != codex ] || c='In Codex it only tells you that a new version is out, and what to type; Codex may ask you to allow a look. `$vid:vid-update`, or a word to this conversation, changes'
  echo "ViD gets frequent updates, often several a week. May it update itself on this computer? Once a day, from 10:00 Central European time, it looks for a new stable version and installs it; you use it from your next conversation on. This covers DevAgent on this computer too. $c your answer at any time." && mkdir -p "$M/put" "$M/asked" 2>/dev/null; exit 0; fi
# js: a JSON list of objects on standard input as `<object> TAB <key> TAB <value>` lines, a list or an object in one that is not empty as the value `{}`
js() { tr '\n' ' ' | awk '{ s = s $0 } END { n = length(s); for (i = 1; i <= n; i++) { c = substr(s, i, 1)
    if (c == "\"") { v = ""; for (i++; i <= n; i++) { c = substr(s, i, 1); if (c == "\\") { i++; c = substr(s, i, 1); v = v (c == "t" || c == "n" ? " " : c) } else if (c == "\"") break; else v = v c }
      if (d == 2 && !k) { key = v; k = 1 } else if (d == 2) out(v); else if (d > 2) full = 1; continue }
    if (c == "[" || c == "{") { d++; if (d == 2) { o++; k = 0 } else if (d == 3) full = 0; else if (d > 3) full = 1; continue }
    if (c == "]" || c == "}") { if (d == 2) out(""); if (d == 3 && full) { out("{}") } else if (d == 3) k = 0; d--; continue }
    if (c == ",") { if (d == 2) { out(""); k = 0 } continue }
    if (c ~ /[ :]/) continue; if (d == 2 && k) w = w c; else if (d > 2) full = 1 } }
    function out(x) { if (x == "") x = w; if (k && x != "") print o "\t" key "\t" x; if (x != "") k = 0; w = "" }'; }
CLD=''; if net_has claude; then CLD=claude; else case ${CLAUDE_CODE_EXECPATH:-} in /*|?:[\\/]*) [ ! -f "$CLAUDE_CODE_EXECPATH" ] || [ ! -x "$CLAUDE_CODE_EXECPATH" ] || CLD=$CLAUDE_CODE_EXECPATH ;; esac; fi
cl() { [ -n "$CLD" ] || return 1; NET_L=60; net_call "claude $1 $2" short command "$CLD" "$@" 2> "$W/err"; }
why() { _w=${NETW:-$(grep . "$W/err" 2>/dev/null | tail -n 1)}; printf '%s\n' "${_w:-it gave no reason}" | cut -c1-200; }
# installs: into $W/in, `<scope> TAB <version> TAB <folder> TAB <its project's folder> TAB <error>` for each install that applies here; 1 when the list could not be read
P2=$(cd "$P" && pwd -P); P3=$(command git -C "$P" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || :); P3=${P3%/.git}
installs() { : > "$W/in"; cl plugin list --json > "$W/l" && case $(tr -d '[:space:]' < "$W/l" | cut -c1) in '[') ;; *) false ;; esac || return 1
  js < "$W/l" | awk -F'\t' -v id="vid@$MP" '{ if ($1 != o) { p(); o = $1; split("", f) } f[$2] = $3 } function p() { if (f["id"] == id) printf "%s\t%s\t%s\t%s\t%s\n", h("scope"), h("version"), h("installPath"), h("projectPath"), f["errors"] f["error"] } function h(k) { return f[k] == "" ? "-" : f[k] } END { p() }' > "$W/la"
  while IFS=$TAB read -r s v f p e; do case $s in user) ;; local|project) q=$(cd "$p" 2>/dev/null && pwd -P) || continue; [ "$q" = "$P2" ] || [ "$q" = "$P3" ] || continue ;; *) continue ;; esac
    printf '%s\t%s\t%s\t%s\t%s\n' "$s" "$v" "$f" "$p" "$e" >> "$W/in"; done < "$W/la"; }
low() { cut -f 2 "$W/in" | { m=''; while read -r v; do [ -n "$m" ] && ! vgt "$m" "$v" || m=$v; done; echo "$m"; }; }
# whole <version>: every install that applies has it, with no error and its folder there; else BAD names the first that has not
whole() { BAD=''; while IFS=$TAB read -r s v f p e; do [ "$v" = "$1" ] && [ -z "$e" ] && [ -d "$f" ] || { case $s in user) BAD="the person's install" ;; *) BAD="this project's own install ($s)" ;; esac; BAD="$BAD is at $v${e:+, with an error}"; [ -d "$f" ] || BAD="$BAD, its folder missing"; return 1; }; done < "$W/in"; [ -s "$W/in" ]; }
# once <key> <line>: said once for an install and a version when ViD looks by itself, each time at `now`; kept as the last look's line each time, for status
once() { _k=said/$(printf %s "$R1 $1" | cksum | tr ' ' -); if [ "$CMD" = look ] && { [ -d "$U/$_k" ] || [ -d "$UT/$_k" ]; }; then keep "$2"; return 0; fi; mkdir -p "$M/$_k" 2>/dev/null || :; said_ "$2"; }
SAID=''; said_() { say "$1"; keep "$1"; }
# notin <line>: an install that did not come about; the look, which tries again the next day, says what to do meanwhile
notin() { if [ "$CMD" = look ]; then said_ "${1%.}. ViD tries again tomorrow. To try now: /vid:vid-update now. By hand: /plugin."; else said_ "$1"; fi; }
keep() { SAID=1; { mkdir -p "$M" && printf '%s\t%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$P" "$1" > "$M/last"; } 2>/dev/null || :; }
stable() { case $1 in *.0) return 0 ;; *) return 1 ;; esac; }
AH='on each computer that runs DevAgent, take it there first'
# held: into HELD, why nothing is installed by itself; MKF, the marketplace's folder here
held() { HELD=''; MKF=''; cl plugin marketplace list --json > "$W/l" || return 1; js < "$W/l" | awk -F'\t' -v m="$MP" '{ if ($1 != o) { p(); o = $1; split("", f) } f[$2] = $3 } function p() { if (f["name"] == m) print f["installLocation"] "\t" f["ref"] f["sha"] f["commit"] } END { p() }' > "$W/mk"
  IFS=$TAB read -r MKF _r < "$W/mk" || return 1; [ -n "$MKF" ] || return 1; _h=$(cut -f 2 "$W/in" | grep -v '\.0$' | head -n 1); [ -z "$_h$_r" ] || HELD=${_h:-$I}; }
# pinned: whether the marketplace is held at a branch, tag or commit, read in Claude Code's own file, for where no command can be asked
pinned() { tr '\n' ' ' < "${CLAUDE_CONFIG_DIR:-${HOME:-}/.claude}/plugins/known_marketplaces.json" 2>/dev/null | sed -n 's/.*"'"$MP"'"[[:space:]]*:[[:space:]]*{[^{}]*"source"[[:space:]]*:[[:space:]]*{\([^}]*\)}.*/\1/p' | grep -qE '"(ref|sha|commit)"[[:space:]]*:[[:space:]]*"[^"]'; }
hotfix() { _x=$(sort -u "$W/tags" | while read -r t; do ! vgt "$t" "$1" || [ "${t%.*}" != "${1%.*}" ] || echo "$t"; done | vmax); [ -z "$_x" ] || once "hotfix $_x" "$_x is a hotfix of the version you have; it is taken by hand"; }
vmax() { m=''; while read -r t; do [ -n "$m" ] && ! vgt "$t" "$m" || m=$t; done; [ -z "$m" ] || echo "$m"; }
tags() { GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=true SSH_ASKPASS=true GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=15'; export GIT_TERMINAL_PROMPT GIT_ASKPASS SSH_ASKPASS GIT_SSH_COMMAND; NET_L=20
  git -c credential.helper= ls-remote --tags "$REPO" > "$W/t" 2> "$W/err" || return 1; sed -n 's|^.*refs/tags/v\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)$|\1|p' "$W/t" > "$W/tags"; }
look_() { : > "$W/in"; I=$V; HELD=''
  if [ "$KIND" = claude ] && [ -n "$CLD" ]; then installs || { said_ "could not look today: the list of installs could not be read: $(why)"; return; }
    if [ -s "$W/in" ]; then I=$(low); held || { said_ "could not look today: the marketplace could not be read: $(why)"; return; }; else KIND=folder; fi
  elif [ "$KIND" = codex ]; then I=$({ echo "$V"; for d in "$R1"/*/; do d=${d%/}; echo "${d##*/}" | grep -E '^[0-9]+(\.[0-9]+){4}$'; done; } | vmax)   # an update by hand puts its own folder beside, or in place of, this one
  elif [ "$KIND" = claude ]; then ! pinned && stable "$V" || HELD=$V; fi   # no command: this conversation's version alone is known; another folder of the cache may be another project's
  tags || { _y="could not look today: $(why)"; if [ "$CMD" = look ] && [ -n "$SHUT" ] && [ -z "$AGAIN" ]; then say "look again — ask Codex's permission and run outside its sandbox: sh \"$HERE/update.sh\" look again"; keep "$_y"; else said_ "$_y"; fi; return; }
  S=$(while read -r t; do ! stable "$t" || ! vgt "${t%.*}" "${I%.*}" || echo "$t"; done < "$W/tags" | vmax)
  if [ "$KIND" != claude ] || [ -n "$HELD" ]; then
    case $KIND in codex) y='in Codex ViD does not update itself: it is taken by hand, and Codex then asks you to trust the hook of ViD again' ;; folder) y="this ViD comes from $ROOT, so it does not update itself" ;; *) y="this ViD is held at $HELD, so it does not update itself" ;; esac
    if [ -n "$S" ]; then once "held $S" "$S is out; $y; $AH"
    else H=$(while read -r t; do ! vgt "$t" "$I" || [ "${t%.*}" != "${I%.*}" ] || echo "$t"; done < "$W/tags" | vmax)
      if [ -n "$H" ]; then once "held $H" "$H, a hotfix of the version you have, is out; $y"; elif [ "$CMD" = now ]; then said_ "nothing newer is out than $I; $y"; fi; fi; return; fi
  if [ -z "$CLD" ] && [ -n "$S" ]; then once "by hand $S" "$S is out. ViD found no claude command here, so it cannot update itself. Type /plugin, open Marketplaces, update ViD's, then type /reload-plugins. On each computer that runs DevAgent, take it there first."; return; fi
  if [ -z "$S" ]; then hotfix "$I"; [ "$CMD" != now ] || said_ "$I is the newest stable version$(! vgt "$I" "$V" || echo "; this conversation goes on with $V")"; return; fi
  cl plugin marketplace update "$MP" > "$W/o" || { notin "$S could not be installed: $(why)"; return; }
  O=$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$MKF/.claude-plugin/plugin.json" 2>/dev/null | head -n 1); K=$(sed -n 's/^CONTRACT=\([0-9][0-9]*\).*/\1/p' "$MKF/checks/lib.sh" 2>/dev/null | head -n 1)
  _u=$(cut -f 2 "$W/in" | vmax)   # an install above what is offered would be taken down by the update
  if ! stable "${O:-none}" || ! vgt "$O" "$I" || vgt "$_u" "$O"; then once "offered $S ${O:-none}" "$S is out, but the marketplace offers ${O:-no version}, so nothing is installed"; return; fi
  if [ "$CMD" = look ] && [ "${K:-0}" -gt "$CONTRACT" ]; then once "contract $O" "$O changes how ViD and DevAgent talk. On each computer that runs DevAgent take it first with /vid:vid-update now and start DevAgent again, then the same for ViD."; return; fi
  : > "$W/fail"; cp "$W/in" "$W/todo"; while IFS=$TAB read -r s v f p e; do [ "$v" != "$O" ] || continue; case $s in user) q=$P2 ;; *) q=$p ;; esac
    ( cd "$q" && cl plugin update "vid@$MP" --scope "$s" > "$W/o" 2>&1 || why >> "$W/fail" ) < /dev/null; done < "$W/todo"
  # the list alone says what is installed: exit 0 also comes where nothing was updated
  installs || { notin "$O could not be installed: the list of installs could not be read again, so what is installed is not known"; return; }
  whole "$O" || { notin "$O could not be installed: ${BAD:-no install is listed}$(sed -n '1s/^/: /p' "$W/fail")"; return; }
  if [ "$V" = "$O" ]; then said_ "$O is now in every install of ViD here"
  else said_ "$O is installed; this conversation goes on with $V. The new one is used from your next conversation, or here once no step is under way: type /reload-plugins, then the ViD command again."; fi
  hotfix "$O"; }
case $CMD in
  look|now) look_; [ -n "$SAID" ] || keep 'nothing new' ;;
  newest) [ "$KIND" = claude ] && installs && n=$(low) && [ -n "$n" ] && vgt "$n" "$V" && whole "$n" && cut -f 3 "$W/in" | head -n 1 ;;
  status) say "this conversation runs $V"
    case $KIND in codex) say 'in Codex ViD does not update itself' ;; folder) say "this ViD comes from $ROOT, so it does not update itself" ;;
      *) if installs && [ -s "$W/in" ]; then I=$(low); say "installed, from the marketplace $MP: $(awk -F'\t' '{ printf "%s%s (%s)", (NR > 1 ? ", " : ""), $2, ($1 == "user" ? "the person'"'"'s" : "this project'"'"'s own, " $1) }' "$W/in")"
           if held && [ -n "$HELD" ]; then say "held at $HELD, so it does not update itself"; fi
           ! js < "${CLAUDE_CONFIG_DIR:-${HOME:-}/.claude}/plugins/known_marketplaces.json" 2>/dev/null | awk -F'\t' -v m="${MKF:-/-}" '$2 == "installLocation" && $3 == m { a[$1] = 1 } $2 == "autoUpdate" && $3 == "true" { b[$1] = 1 } END { for (o in a) if (o in b) f = 1; exit !f }' || say "Claude Code's own auto-update is on for this marketplace too; /plugin switches it"
         elif [ -z "$CLD" ]; then say 'the installs could not be read: ViD found no claude command here'; else say 'the installs could not be read'; fi ;; esac
    case $A in on|off) say "the answer is $A, since $(printf '%s\n' "$ANS" | cut -f 2 | cut -c1-10): \"$(printf '%s\n' "$ANS" | cut -f 3)\"" ;; *) say 'the question whether ViD may update itself on this computer is open' ;; esac
    cat "$UT/last" "$U/last" 2>/dev/null | LC_ALL=C sort -s -k 1,1 | tail -n 1 > "$W/last"; if [ -s "$W/last" ]; then say "the last look, $(cut -f 1 "$W/last"), in $(cut -f 2 "$W/last"): $(cut -f 3 "$W/last")"; else say 'no look yet'; fi ;;
esac
exit 0
