#!/bin/sh
# Purpose: Slack replies the owner approves (BL-B4, F-47): the drafts, the owner's approvals and sends, and the gates between them,
# kept in .vid/next/slack-send/ with the owner's name list, .vid/next/slack-names. It never posts: the vid-slack skill posts, through
# the session's Slack connector, exactly what `send` printed, then records the post with `sent`. A draft is written once and never
# changed; any change is a new draft, a new id, never reused. The owner's words are the command alone (`approve S-<n>`, `send S-<n>`,
# `drop S-<n>`: any case, spaces at the ends and one closing . or ! aside). Every command but list and card refuses unless
# `slack-channels:` in .vid/tw/settings names channels. Mentions are `@<handle>` (at the text's start or after a character that is no
# letter, digit, . or _), each on the name list, resolved once, at draft, into the draft's `tag:` lines; a text holding Slack's own
# coded forms (<@, <!, <#) is refused. A target comes from its link alone, its channel (and its cid) checked against --channel's id.
# Run at the top of ViD's repository. One line of output a part; exit 0 done, 1 refused (nothing written), 2 usage.
# Usage: sh checks/slack.sh <command>, one of
#   name <handle> <member id> "<the person's name>" --words "<the owner's words>"   adds or replaces a line of the name list
#   draft --channel <name> <id> [--reply <link> <author> <time> "<first line>" | --react <emoji> <link> <author> <time> "<first line>"]
#         (--text-file <f> | --from <item>[:<k>]) [--replaces S-<m>]   writes the draft and prints its card; a reaction takes no text
#   card S-<n>                                   prints the card again, without the first line of the message it answers: `draft` shows that once and
#                                                writes `first: -`, since the drafts are saved on GitHub and those words are somebody else's
#   approve S-<n> --words "<the owner's words>"  a drafted draft: records the approval and the draft's hash, prints the confirmation line
#   send S-<n> --words "<the owner's words>"     the gate, an approved draft unchanged since its approval: records `sending`, writes
#                                                S-<n>.send and prints it (channel, thread, then react or text), the values to post
#   sent S-<n> <link>                            a sending draft: records the post and its link
#   refused S-<n> "<why>"                        an approved or sending draft: records a send that did not happen, prints the paste-ready text
#   drop S-<n> --words "<the owner's words>"     a drafted or approved draft out of the open list
#   list                                         one line per open draft (drafted, approved or sending), with the time of its state
# serves: tickets
set -eu
HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/lib.sh"
D=.vid/next/slack-send; LOG=$D/log; NL=.vid/next/slack-names; TB=$(printf '\t'); CR=$(printf '\r'); NLC='
'
usage() { sed -n '/^# Usage: /,/^# serves:/p' "$0" | sed '$d; s/^# Usage: /usage: /; s/^#  //' >&2; exit 2; }
refuse() { echo "slack: $*" >&2; exit 1; }
X=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$X"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "slack.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
one() { printf '%s' "$1" | tr '\t\r\n' '   '; }   # free text (words, a why, a name) kept on one line of a record
# tok <value> <ERE>: a single-token value checked whole, never line by line: no tab, carriage return or newline in it, and the
# pattern matched by all of it
tok() { case $1 in *"$TB"*|*"$CR"*|*"$NLC"*) return 1 ;; esac; printf '%s\n' "$1" | grep -Eq "$2"; }
setup() { _sc=$(skey slack-channels); [ -n "$_sc" ] && [ "$_sc" != none ] || refuse 'Slack is not set up in this project (slack-channels:)'; }
state() { awk -F'\t' -v s="$1" '$2 == s { x = $3 } END { print x }' "$LOG" 2>/dev/null; }
since() { awk -F'\t' -v s="$1" '$2 == s { x = $1 } END { print x }' "$LOG" 2>/dev/null; }
logl() { printf '%s\t%s\t%s\t%s\n' "$(stamp)" "$1" "$2" "$(one "$3")" >> "$LOG"; }
hashd() { cksum < "$D/$1" | awk '{ print $1 "-" $2 }'; }
sid() { case ${1:-} in S-[1-9]|S-[1-9]*[0-9]) case ${1#S-} in *[!0-9]*) usage ;; esac ;; *) usage ;; esac; [ -f "$D/$1" ] || refuse "there is no draft $1"; }
words() { _w=$(printf '%s' "$3" | tr '\t\r\n' '   ' | tr '[:upper:]' '[:lower:]' | sed 's/^ *//; s/ *$//; s/[.!]$//; s/ *$//' | tr -s ' ')
  [ "$_w" = "$1 $(printf '%s' "$2" | tr '[:upper:]' '[:lower:]')" ] || refuse "the words are not \"$1 $2\""; }
must() { _s=$(state "$1"); shift 1; for _o in "$@"; do [ "$_s" != "$_o" ] || return 0; done; refuse "$I is $_s: it takes no such step"; }
# the draft's fields, read before its `text:` line; its text, after; its tag lines, `<handle> <member id> <name>`
fld() { awk -v k="$2: " '$0 == "text:" { exit } index($0, k) == 1 { print substr($0, length(k) + 1); exit }' "$D/$1"; }
dtext() { awk 'f { print } $0 == "text:" && !f { f = 1 }' "$D/$1"; }
tags() { awk '$0 == "text:" { exit } index($0, "tag: ") == 1 { print substr($0, 6) }' "$D/$1"; }
names() { tags "$1" | awk '{ sub(/^[^ ]+ [^ ]+ /, ""); o = o (o == "" ? "" : ", ") $0 } END { print (o == "" ? "no one" : o) }'; }
# ment(s, mode): the mentions of one line — mode list prints each handle; id and name write each tagged handle as <@id> or @name
MA='function ment(s, mode,   o, i, n, c, h, j) { o = ""; n = length(s); i = 1
    while (i <= n) { c = substr(s, i, 1)
      if (c == "@" && (i == 1 || substr(s, i - 1, 1) !~ /[A-Za-z0-9._]/)) { j = i + 1; h = ""
        while (j <= n && substr(s, j, 1) ~ /[A-Za-z0-9._-]/) { h = h substr(s, j, 1); j++ }
        while (h ~ /[.-]$/) { h = substr(h, 1, length(h) - 1); j-- }
        if (h != "") { if (mode == "list") print h; else if (h in ID) o = o (mode == "id" ? "<@" ID[h] ">" : "@" NM[h]); else o = o "@" h; i = j; continue } }
      o = o c; i++ }
    return o }'
resolve() { tags "$1" > "$X/tags"; dtext "$1" | awk -v TF="$X/tags" -v mode="$2" "$MA"'
  BEGIN { while ((getline l < TF) > 0) { h = l; sub(/ .*/, "", h); r = substr(l, length(h) + 2); i = r; sub(/ .*/, "", i); ID[h] = i; NM[h] = substr(r, length(i) + 2) } }
  { print ment($0, mode) }'; }
chan() { _c=$(fld "$1" channel); printf '%s (%s)\n' "${_c% *}" "${_c##* }"; }
target() { printf "%s's %s message" "$(fld "$1" author)" "$(fld "$1" at)"; }
card() { _k=$(fld "$1" kind); _r=$(fld "$1" reply); _e=$(fld "$1" react); _q=${2:+ \"$2\"}
  if [ "$_k" = reaction ]; then set -- "$1" "${_e%% *}" "$(printf '%s' "$_e" | cut -d' ' -f2)"
    echo "$1 ($(state "$1")): a reaction :$2: in $(chan "$1")"; echo "on: $(target "$1")$_q $3"
  elif [ "$_r" = - ]; then echo "$1 ($(state "$1")): a new message in $(chan "$1")"
  else echo "$1 ($(state "$1")): a reply in $(chan "$1")"; echo "to: $(target "$1")$_q ${_r% *}"; fi
  [ "$_k" = reaction ] || echo "tags: $(names "$1")"
  _f=$(fld "$1" from); [ "$_f" = - ] || echo "from: the panel's $_f"; _p=$(fld "$1" replaces); [ "$_p" = - ] || echo "replaces: $_p"
  [ "$_k" = reaction ] || { echo 'text:'; dtext "$1"; }; }
desc() { _k=$(fld "$1" kind); _r=$(fld "$1" reply)
  if [ "$_k" = reaction ]; then _e=$(fld "$1" react); echo "a reaction :${_e%% *}: in $(chan "$1") on $(printf '%s' "$_e" | cut -d' ' -f2)"
  elif [ "$_r" = - ]; then echo "a new message in $(chan "$1")"; else echo "a reply in $(chan "$1") to ${_r% *}"; fi; }
nextid() { { ls "$D" 2>/dev/null | sed -n 's/^S-\([0-9][0-9]*\)$/\1/p'; awk -F'\t' '$2 ~ /^S-[0-9]+$/ { print substr($2, 3) }' "$LOG" 2>/dev/null; } |
  awk 'BEGIN { m = 0 } $1 + 0 > m { m = $1 + 0 } END { print m + 1 }'; }
# plink <link>: `<channel id> <ts> <thread ts> <cid or ->` of a message's link, or exit 1 when it is not one
plink() { printf '%s\n' "$1" | awk 'NR > 1 { exit 1 }
  { if (!match($0, /^https:\/\/[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.slack\.com\/archives\/[A-Za-z0-9]+\/p[0-9]+/)) exit 1
    b = substr($0, 1, RLENGTH); r = substr($0, RLENGTH + 1); if (r != "" && substr(r, 1, 1) != "?") exit 1
    n = split(b, p, "/"); ch = p[n - 1]; d = substr(p[n], 2); if (length(d) < 7) exit 1
    ts = substr(d, 1, length(d) - 6) "." substr(d, length(d) - 5); th = ts; cid = "-"
    if (r != "") { m = split(substr(r, 2), q, "&"); for (i = 1; i <= m; i++) { e = index(q[i], "="); k = e ? substr(q[i], 1, e - 1) : q[i]; v = e ? substr(q[i], e + 1) : ""
        if (k == "thread_ts") { if (v !~ /^[0-9]+\.[0-9]+$/) exit 1; th = v } else if (k == "cid") { if (v !~ /^[A-Za-z0-9]+$/) exit 1; cid = v } } }
    print ch, ts, th, cid }'; }

C=${1:-}; [ $# -gt 0 ] && shift || usage
WD=''; getw() { [ "${1:-}" = --words ] && [ $# = 2 ] || usage; WD=$2; }
case $C in
  name)
    [ $# = 5 ] || usage; H=$1; M=$2; P=$(one "$3"); shift 3; getw "$@"; setup
    tok "$H" '^[A-Za-z0-9]([A-Za-z0-9._-]*[A-Za-z0-9_])?$' || refuse "$H is no handle (letters, digits, . _ -)"
    tok "$M" '^[UW][A-Za-z0-9]+$' || refuse "$M is no Slack member id"
    [ -n "$(printf '%s' "$P" | tr -d ' ')" ] || refuse 'the name is empty'; [ -n "$(printf '%s' "$WD" | tr -d ' \t\n')" ] || refuse 'the owner'"'"'s words are empty'
    mkdir -p "$D"; { awk -F'\t' -v h="$H" '$1 != h' "$NL" 2>/dev/null || :; printf '%s\t%s\t%s\n' "$H" "$M" "$P"; } > "$X/nl"; put "$NL" < "$X/nl"
    logl name "$H" "$M $WD"; echo "name @$H: $P ($M)" ;;
  draft)
    CN='' CI='' MODE=new RL='' RA='' RT='' RF='' EM='' TF='' FR='' RP='' IT=''
    while [ $# -gt 0 ]; do case $1 in
      --channel) [ $# -ge 3 ] || usage; CN=$2; CI=$3; shift 3 ;;
      --reply) [ $# -ge 5 ] && [ "$MODE" = new ] || usage; MODE=reply; RL=$2; RA=$3; RT=$4; RF=$5; shift 5 ;;
      --react) [ $# -ge 6 ] && [ "$MODE" = new ] || usage; MODE=react; EM=$2; RL=$3; RA=$4; RT=$5; RF=$6; shift 6 ;;
      --text-file) [ $# -ge 2 ] && [ -z "$TF$FR" ] || usage; TF=$2; shift 2 ;;
      --from) [ $# -ge 2 ] && [ -z "$TF$FR" ] || usage; FR=$2; shift 2 ;;
      --replaces) [ $# -ge 2 ] && [ -z "$RP" ] || usage; RP=$2; shift 2 ;;
      *) usage ;; esac; done
    [ -n "$CN" ] || usage; if [ "$MODE" = react ]; then [ -z "$TF$FR" ] || usage; else [ -n "$TF$FR" ] || usage; fi
    setup
    tok "$CN" '^[^[:space:]]+$' || refuse "the channel's name \"$CN\" is empty or holds a space"
    tok "$CI" '^[CDG][A-Za-z0-9]+$' || refuse "$CI is no Slack channel id"
    TS=''; TH=''
    if [ "$MODE" != new ]; then tok "$RL" '^https://[^[:space:]]+$' && L=$(plink "$RL") || refuse "$RL is not a Slack message's link"
      set -- $L; [ "$1" = "$CI" ] || refuse "the link's channel ($1) is not $CN ($CI)"; [ "$4" = - ] || [ "$4" = "$CI" ] || refuse "the link's channel ($4) is not $CN ($CI)"
      TS=$2; TH=$3; RA=$(one "$RA"); RT=$(one "$RT"); RF=$(one "$RF" | awk '{ print substr($0, 1, 80) }')
      [ -n "$RA" ] && [ -n "$RT" ] || refuse "the target's author and time are needed"; fi
    [ "$MODE" != react ] || tok "$EM" '^[a-z0-9_+-]+$' || refuse "$EM is no emoji name (lower-case letters, digits, _ + -)"
    : > "$X/text"
    if [ -n "$TF" ]; then [ -f "$TF" ] && [ -r "$TF" ] || refuse "$TF cannot be read"; awk '{ print }' "$TF" > "$X/text"
    elif [ -n "$FR" ]; then tok "$FR" '^[^[:space:]]+$' || refuse "$(one "$FR") is no item of the panel"; IT=$FR; K=1; case $FR in *:*) case ${FR##*:} in ''|*[!0-9]*) ;; *) K=${FR##*:}; IT=${FR%:*} ;; esac ;; esac
      SO=.vid/decide/queue/sorted; [ -f "$SO" ] || refuse 'there is no sorted panel (.vid/decide/queue/sorted)'
      blk() { awk -v it="$IT" '$1 == "line" { n = split($NF, a, ","); for (i = 1; i <= n; i++) if (a[i] == it) f = 1 } END { exit !f }' "$SO"; }
      blk || refuse "no block of the panel holds $IT"
      awk -v it="$IT" -v k="$K" '$1 == "line" { if (on) exit; n = split($NF, a, ","); for (i = 1; i <= n; i++) if (a[i] == it) on = 1; next }
        on && index($0, "message ") == 1 && ++m == k + 0 { print substr($0, 9); exit }' "$SO" > "$X/text"
      [ -s "$X/text" ] || refuse "the panel's $IT has no message $K"; fi
    if [ "$MODE" != react ]; then grep -q '[^[:space:]]' "$X/text" || refuse 'the text is empty'
      CF=$(grep -oE '<[@!#][^>[:space:]]*>?' "$X/text" | head -n 1 || :); [ -z "$CF" ] || refuse "the text holds Slack's coded form $CF: write the mention as @<handle>"
      awk "$MA"'{ ment($0, "list") }' "$X/text" | awk '!s[$0]++' > "$X/handles"
      if [ -s "$NL" ]; then awk -F'\t' 'NR == FNR { N[$1] = 1; next } !($0 in N)' "$NL" "$X/handles" > "$X/off"; else cp "$X/handles" "$X/off"; fi
      if [ -s "$X/off" ]; then while IFS= read -r h; do echo "slack: @$h is not on your name list: add it on the owner's words (slack.sh name), or write it without @" >&2; done < "$X/off"; exit 1; fi
    else : > "$X/handles"; fi
    if [ -n "$RP" ]; then I=$RP; sid "$RP"; _s=$(state "$RP"); case $_s in drafted|approved) ;; *) refuse "$RP is $_s: it cannot be replaced" ;; esac; fi
    mkdir -p "$D"; N=$(nextid); I=S-$N; [ ! -e "$D/$I" ] || refuse "$I is already written"
    { printf 'kind: %s\nchannel: %s %s\n' "$([ "$MODE" = react ] && echo reaction || echo message)" "$CN" "$CI"
      if [ "$MODE" = reply ]; then printf 'reply: %s %s\n' "$RL" "$TH"; else echo 'reply: -'; fi
      if [ "$MODE" = react ]; then printf 'react: %s %s %s\n' "$EM" "$RL" "$TS"; else echo 'react: -'; fi
      printf 'author: %s\nat: %s\nfirst: -\n' "${RA:--}" "${RT:--}"
      while IFS= read -r h; do awk -F'\t' -v h="$h" '$1 == h { print "tag: " $1 " " $2 " " $3; exit }' "$NL"; done < "$X/handles"
      printf 'from: %s\nreplaces: %s\nmade: %s\ntext:\n' "${IT:--}" "${RP:--}" "$(stamp)"
      [ "$MODE" = react ] || cat "$X/text"; } > "$X/draft"
    put "$D/$I" < "$X/draft"
    { printf '%s\t%s\tdrafted\t-\n' "$(stamp)" "$I"; [ -z "$RP" ] || printf '%s\t%s\treplaced\t%s\n' "$(stamp)" "$RP" "$I"; } >> "$LOG"
    card "$I" "$RF" ;;
  card) [ $# = 1 ] || usage; I=$1; sid "$1"; card "$1" ;;
  approve)
    [ $# = 3 ] || usage; I=$1; shift; getw "$@"; setup; sid "$I"; words approve "$I" "$WD"; must "$I" drafted
    logl "$I" approved "$(hashd "$I") $WD"
    if [ "$(fld "$I" kind)" = reaction ]; then _e=$(fld "$I" react); echo "React :${_e%% *}: to $(target "$I") in $(chan "$I")? Say \"send $I\"."
    else if [ "$(fld "$I" reply)" = - ]; then _t='as a new message'; else _t="in reply to $(target "$I")"; fi
      _n=$(names "$I"); echo "Send $I to $(chan "$I"), $_t, tagging $_n? Say \"send $I\"."; fi ;;
  send)
    [ $# = 3 ] || usage; I=$1; shift; getw "$@"; setup; sid "$I"; words send "$I" "$WD"; must "$I" approved
    _h=$(awk -F'\t' -v s="$I" '$2 == s && $3 == "approved" { x = $4 } END { sub(/ .*/, "", x); print x }' "$LOG")
    [ "$_h" = "$(hashd "$I")" ] || refuse "$I changed after its approval: draft it again for a new id"
    _c=$(fld "$I" channel); _r=$(fld "$I" reply)
    { echo "channel ${_c##* }"; if [ "$_r" = - ]; then echo 'thread -'; else echo "thread ${_r##* }"; fi
      if [ "$(fld "$I" kind)" = reaction ]; then _e=$(fld "$I" react); echo "react ${_e%% *} ${_e##* }"; else echo text; resolve "$I" id; fi; } > "$X/send"
    put "$D/$I.send" < "$X/send"; logl "$I" sending "$WD"; cat "$D/$I.send" ;;
  sent)
    [ $# = 2 ] || usage; I=$1; setup; sid "$I"; must "$I" sending
    tok "$2" '^https://[^[:space:]]+$' || refuse "$(one "$2") is no link"; logl "$I" sent "$2"; echo "$I sent: $2"
    # DEC-2: a reply to a message a look put on the owner's list answers it
    _r=$(fld "$I" reply); case $_r in ''|-) ;; *) [ ! -f .vid/next/looked ] || sh "$HERE/look.sh" replied "${_r% *}" || : ;; esac ;;
  refused)
    [ $# = 2 ] || usage; I=$1; W=$(one "$2" | sed 's/^ *//; s/ *$//; s/\.$//'); setup; sid "$I"; must "$I" approved sending
    [ -n "$W" ] || refuse 'the why is empty'; logl "$I" refused "$W"
    if [ "$(fld "$I" kind)" = reaction ]; then _e=$(fld "$I" react); echo "$I not sent: $W. Paste this into $(chan "$I"), as a reaction :${_e%% *}: on $(printf '%s' "$_e" | cut -d' ' -f2)."
    else _r=$(fld "$I" reply); if [ "$_r" = - ]; then _t=''; else _t=", in reply to ${_r% *}"; fi
      echo "$I not sent: $W. Paste this into $(chan "$I")$_t:"; resolve "$I" name; fi ;;
  drop)
    [ $# = 3 ] || usage; I=$1; shift; getw "$@"; setup; sid "$I"; words drop "$I" "$WD"; must "$I" drafted approved
    logl "$I" dropped "$WD"; echo "$I dropped" ;;
  list)
    [ $# = 0 ] || usage; [ -f "$LOG" ] || exit 0
    awk -F'\t' '$2 ~ /^S-[0-9]+$/ { s[$2] = $3 } END { for (i in s) if (s[i] == "drafted" || s[i] == "approved" || s[i] == "sending") print substr(i, 3) }' "$LOG" | sort -n |
      while IFS= read -r n; do [ -f "$D/S-$n" ] || continue; echo "S-$n $(state "S-$n") since $(since "S-$n"): $(desc "S-$n")"; done ;;
  *) usage ;;
esac
exit
