#!/bin/sh
# Purpose: the look (DEC-2, docs/specs/DEC-2-SPEC.md; GitHub manual), in two parts that stand alone: `collect` writes down whole, in people's own
# words, what was written since the last look that can reach the owner; `done` takes what fresh agents (skills/vid-read/passes/look.md), one a file, say of it
# and puts it on the owner's list. The script judges nothing.
# Usage: sh checks/look.sh <command>, one of
#   collect <GitHub's newest update, or ->   from round.sh read, when that is newer than the last look or chat was read: the words into
#                   .vid/round/said/<n>.md, a new <n> when there is more than in the one waiting, and
#                   `look due — <k> on GitHub, <m> in chat: .vid/round/said/<n>.md` printed. With nothing in it by anyone but the owner or ViD, the mark
#                   moves and nothing is printed. GitHub unread: `look unread — <why>`, the mark as it was, what chat holds still looked at.
#                   (docs/specs/FIRST-LOOK-SPEC.md) Over 240,000 bytes, more than one agent can read: several files, <n>.md, <n>-2.md, …, an issue or pull request
#                   whole in one, `look due — … in chat, in <f> files: .vid/round/said/<n>.md to <n>-<f>.md`. While they wait nothing is read or written, and that
#                   line is said again with the files that still need an agent; what came since is for the next look
#   done <n>        the agent's answer to <n>.md, the newest alone, .vid/round/look/answer-<n>, a line each: `waits — <link> — <words>`, a link of
#                   the words, one item of the owner's list, once ever; `settled — <B<n>> — <why>`, an open item an earlier look added, done; or
#                   `nothing`. With several files an answer each, answer-<n>, answer-<n>-2, …: all are taken or none, each one missing or refused named. On the
#                   owner's word alone, a file no agent could read: the one line `unread — <why>`, its path said. Then the mark moves, once
#   replied <link>  (slack.sh sent) a reply to that chat message went out: its item is done
# Records: .vid/next/look, `<UTC> <UTC>`, the mark, never within two minutes of the read, so that what came while it ran is read next time, and
# GitHub's newest update looked at, past which there is something to read; then `<link> <time>`
# of each thing seen from there on; .vid/next/looked, `<link> TAB <item> TAB <UTC>`,
# each entry ever named. Never saved, on this machine alone: .vid/round/said/, the words, kept, each file opening with what was not read; and
# .vid/round/look/, the look under way: chat (the words the vid-read skill read there), places (`read — <place>`, `not read — <place>: <why>`, its own
# lines too), due, list-<n> (the owner's list, for the agent), answer-<n>, to, cn, and marks,
# how far each place of chat was read, put into .vid/next/slack-read only once its words were looked at. A first look goes 14 days back,
# and leaves out, counted, each item on which nobody but the owner wrote. What ViD wrote with the owner's sign-in is no one's words (lib.sh OWNF): of its answers
# alone the first line stands, named ViD's, where a person wrote or an item of a look is open; a draft of its sent in chat (slack-send/log) is named so.
# serves: tickets
set -eu
HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/lib.sh"
L=.vid/round/look; S=.vid/round/said; X=$(cat "$L/due" 2>/dev/null || :); MK=.vid/next/look; LD=.vid/next/looked; BL=.vid/decide/queue/backlog; TAB=$(printf '\t')
die() { echo "ViD look: $*" >&2; exit 1; }
# moved: the mark, and the look under way gone; what chat was given since the words were written stays, for the next look
moved() { mkdir -p .vid/next; put "$MK" < "$L/to"; rm -rf "$L.new"; mkdir "$L.new"; tail -n "+$(($(cat "$L/cn") + 1))" "$L/chat" 2>/dev/null > "$L.new/chat" || :; if [ -s "$L.new/chat" ]; then cp "$L/places" "$L/marks" "$L.new/" 2>/dev/null || :
    elif [ -s "$L/marks" ]; then { cat "$L/marks"; [ ! -f .vid/next/slack-read ] || cat .vid/next/slack-read; } | awk 'NF { k = $0; sub(/ [^ ]*$/, "", k) } NF && !s[k]++' > "$L.new/sr"; put .vid/next/slack-read < "$L.new/sr"; fi
  rm -rf "$L"; if [ -s "$L.new/chat" ]; then mv "$L.new" "$L"; else rm -rf "$L.new"; fi; }
# parts: the names of the files of the look that waits, their number from its line (look/say); chk <name>: why `done` would not take its answer,
# in a line, or nothing: the one check, for `done` and for the line `collect` says again
parts() { echo "$X"; sed -n 's/^look due — .* in \([0-9][0-9]*\) files: .*/\1/p' "$L/say" 2>/dev/null | awk -v x="$X" '{ for (i = 2; i <= $1; i++) print x "-" i }'; }
chk() { A=$L/answer-$1; [ -f "$A" ] || { echo "there is no $A"; return 0; }
  awk -v T="$S/$1.md" -v LD="$LD" 'function no(w) { print w ": " substr($0, 1, 120); bad = 1; exit } { sub(/\r$/, "") } /^[ \t]*$/ { next } { n++ }
    BEGIN { while ((getline l < T) > 0) X = X l "\n"; while ((getline l < LD) > 0) { split(l, x, "\t"); LK[x[2]] = 1 } }
    $0 == "nothing" { next } /^unread — [^ ]/ { u = 1; next } { split($0, p, " — "); if (p[3] == "" || p[1] !~ /^(waits|settled)$/) no("a line of neither form") }
    p[1] == "waits" && (p[2] !~ /^https:\/\/[^ ]+$/ || !index(X, p[2])) { no("a link that is not in the words") }
    p[1] == "settled" && !(p[2] in LK) { no("no item of an earlier look") }
    END { if (u && n > 1 && !bad) print "`unread` stands alone: a file is read, or it is not"; if (!n && !bad) print "an empty answer: `nothing` says that nothing waits" }' "$A" | head -n 1; }
case ${1:-} in
  collect) [ $# -eq 2 ] || die 'usage — sh checks/look.sh collect <newest update, or ->'
    # a look in several files is finished before another begins: while they are there nothing is read or written, chat's count (cn) neither, and
    # its line is said again with the files that need an agent. One of them gone: the look is made anew
    if [ -n "$X" ] && [ -f "$S/$X-2.md" ] && [ -f "$L/list-$X" ] && [ -f "$L/to" ]; then W=''; for s in $(parts); do [ -f "$S/$s.md" ] || { W=-; break; }; [ -z "$(chk "$s")" ] || W="$W${W:+, }$s.md"; done
      [ "$W" = - ] || { echo "$(cat "$L/say") — still to read: ${W:-none, sh checks/look.sh done $X takes the answers}; what came since is for the next look"; exit 0; }; fi
    mkdir -p "$L" "$S"; echo 0 > "$L/cn"; [ ! -f "$L/chat" ] || wc -l < "$L/chat" | tr -d ' ' > "$L/cn"
    N=$(($(ls "$S" | sed -n 's/^\([0-9][0-9]*\)\.md$/\1/p' | sort -n | tail -n 1) + 1)); UN=''; FIRST=''
    read -r SN HA 2>/dev/null < "$MK" || SN=''; HA=${HA:-$SN}; [ -n "$SN" ] || { FIRST=1; SN=$(($(date +%s) - 1209600)); SN=$(date -u -r "$SN" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$SN" '+%Y-%m-%dT%H:%M:%SZ'); }
    BE=$(($(date +%s) - 120)); BE=$(date -u -r "$BE" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$BE" '+%Y-%m-%dT%H:%M:%SZ')
    : > "$L/raw"; if [ "$2" = - ] || [ "$2" \> "$HA" ]; then if ! VID_CALLER=look sh "$HERE/github.sh" look-read "$SN" > "$L/raw" 2> "$L/e"; then UN=$(tail -n 1 "$L/e"); echo "look unread — $UN"; : > "$L/raw"; [ -s "$L/chat" ] || exit 0; fi; fi
    ME=$(sed -n "s/^me$TAB//p" "$L/raw"); grep -v "^me$TAB" "$L/raw" | sort -t "$TAB" -s -k1,1 -k5,5 > "$L/r1" || :   # each item before what is said on it, that by its time
    LC_ALL=C awk -F'\t' -v ME="$ME" -v SN="$SN" -v BE="$BE" -v HA="$HA" -v AN="$2" -v UN="$UN" -v FIRST="$FIRST" -v CN="$(skey slack-channels)" -v DM="$(skey slack-direct)" -v MK="$MK" -v LD="$LD" -v BL="$BL" -v CH="$L/chat" -v PL="$L/places" -v TO="$L/to" -v TX="$S/$N.md" -v SD="$S" -v ST="$N" -v LIM=240000 -v LS="$L/list-$N" -v RD=.vid/round/read -v SG=.vid/next/slack-send/log "$QUESF $OWNF"'
      function un(s) { gsub(/\\\\/, "\001", s); gsub(/\\r/, "", s); gsub(/\\t/, " ", s); gsub(/\\n/, "\n", s); gsub(/\001/, "\\", s); sub(/[ \n]+$/, "", s); return s }
      function words(s) { s = un(s); gsub(/\n/, "\n    ", s); return s }
      # own: a post of ViD with the owner\047s sign-in (ownf), or a line of the protocol alone, which the scripts read
      function own(who, s,   a, n, i, k) { n = split(un(s), a, "\n"); if (who == ME && a[1] !~ /^vid: (claimed|started|released|decide)/) return ownf(a[1]); if (a[1] !~ /^vid: /) return 0; for (i = 2; i <= n; i++) if (a[i] !~ /^(by: .*)?[ \t]*$/) k++; return !k }
      function names(s) { return index(tolower(s) " ", "@" tolower(ME)) && tolower(s) " " ~ ("@" tolower(ME) "[^a-z0-9-]") }
      function put_(n, w, t, l, s,   o) { if (t == "" || t < SN || ((l " " t) in SEEN)) return; if (t > NW) NW = t; T[++nt] = t; TL[nt] = l; if (w != ME) { others++; OTH[n] = 1 }
        if (!(n in B)) { O[++no] = n; B[n] = VA[n]; delete VA[n] } NB[n]++; B[n] = B[n] "- " t ", " (w == ME ? "the owner" : w) ", " l "\n    " words(s) "\n" }
      # ans: an answer of ViD, its first line alone, so that a question it answered is not taken for one that waits
      function ans(n, t, l, s,   a, x) { if (t < SN || ((l " " t) in SEEN)) return; split(un(s), a, "\n"); if (a[1] !~ /^RM: /) return; x = "- " t ", ViD, " l "\n    " a[1] "\n"; if (n in B) B[n] = B[n] x; else { if (!(n in VA)) VO[++nv] = n; VA[n] = VA[n] x } }
      BEGIN { while ((getline l < SG) > 0) if (match(l, /sent https:[^ \t]+/)) { l = substr(l, RSTART + 5, RLENGTH - 5); sub(/\?.*/, "", l); SL[l] = 1 }
        while ((getline l < MK) > 0) if (k0++) SEEN[l] = 1
        while ((getline l < RD) > 0) { split(l, x, "\t"); if (x[1] == "ticket") V[x[2]] = "ViD\047s ticket"; if (x[1] == "sub") V[x[4]] = "under ViD\047s ticket #" x[2] }
        while ((getline l < LD) > 0) { split(l, x, "\t"); LK[x[2]] = x[1] } NW = (AN == "-") ? SN : (AN > SN ? AN : SN) }
      $1 == "item" { a = index(tolower($8), "," tolower(ME) ","); H[$2] = ($3 == "pr" ? "pull request" : "issue") " #" $2 ": " un($10) " (" $4 (($2 in V) ? ", " V[$2] : "") (a ? ", assigned to the owner" : "") ($5 == ME ? ", made by the owner" : "") ")"
        R[$2] = $3 == "pr" || ($2 in V) || a || $5 == ME; if ($6 != "Bot" && $5 != ME && $7 >= SN && !own($5, $11) && (R[$2] || names($11))) put_($2, $5, $7, $9, "(opened it) " $11); next }
      $1 == "said" && $3 == ME && own($3, $7) { ans($2, $5, $6, $7); next }
      $1 == "said" && $4 != "Bot" && !own($3, $7) && (R[$2] || ($2 in V) || names($7)) { put_($2, $3, $5, $6, $7) }
      # several files: LIM bytes each, the head counted. part_: the next one; what_: what the one open holds, for the others\047 heads; unit_: an item, or
      # chat, whole in one file; over the limit by itself it alone is split, before a line that begins an entry, and says so on both sides
      function fn(i) { return ST (i == 1 ? "" : "-" i) ".md" }
      function part_() { f++; P_[f] = "" }
      function what_(w) { W_[f] = W_[f] (W_[f] == "" ? "" : ", ") w }
      function unit_(h, b, w,   n, i, a, e, p, m) { if (P_[f] != "" && length(P_[f]) + length(h) + length(b) > ROOM) part_(); what_(w); if (length(h) + length(b) <= ROOM) { P_[f] = P_[f] h b; return }
        sub(/\n$/, "", b); n = split(b, a, "\n"); p = h; e = a[1] "\n"; m = 0; for (i = 2; i <= n + 1; i++) { if (i <= n && a[i] !~ /^- /) { e = e a[i] "\n"; continue }
          if (m && length(p) + length(e) > ROOM - 200) { P_[f] = p "\n(It goes on in " fn(f + 1) ".)\n"; part_(); what_(w); p = h "(It began in " fn(f - 1) ".)\n\n"; m = 0 } p = p e; m = 1; e = a[i] "\n" } P_[f] = p }
      END { while ((getline l < CH) > 0) { if (l ~ /^- /) { k = l; sub(/^.*, /, "", k); sub(/\?.*/, "", k); mv = (k in SL); if (mv) sub(/$/, " (ViD\047s draft, sent on the owner\047s word)", l); else chat++ } if (!mv) CP = 1; C = C l "\n" } while ((getline l < BL) > 0) { split(l, x, "\t"); if (x[3] == "done") continue
            I = I "- " x[1] ", " x[3] ": " x[5] ((x[1] in LK) ? " (an earlier look put it here, from " LK[x[1]] ")" : "") "\n"; if (x[1] in LK) open_++ }
        if (UN != "") NW = SN; if (NW > BE) NW = BE; if (NW < SN) NW = SN; if (UN == "" && AN > HA) HA = AN; print NW " " (HA == "" ? NW : HA) > TO; for (i = 1; i <= nt; i++) if (T[i] >= NW) print TL[i] " " T[i] > TO
        for (l in SEEN) { tm = l; sub(/^.* /, "", tm); if (tm >= NW) print l > TO }
        for (i = 1; i <= nv; i++) if (open_ && (VO[i] in VA)) { O[++no] = VO[i]; B[VO[i]] = VA[VO[i]]; va = 1 }
        # a first look has no question behind it: an item on which nobody but the owner wrote holds none that waits for them
        if (FIRST && !open_) { k = 0; for (i = 1; i <= no; i++) if (O[i] in OTH) { O[++k] = O[i] } else nt -= NB[O[i]]; if (k < no) alone = no - k; no = k }
        if (nt <= 0 && !CP && !va) exit
        # what was not read, said first: what the script knows, and each place of the setup the skill named as not read, or named not at all
        U = (UN != "") ? "- GitHub, since " SN ": " UN "\n" : ""; if (FIRST) U = U "- GitHub before " SN ": this is the first look\n" (alone ? "- GitHub, " alone " item" (alone == 1 ? "" : "s") " on which nobody but the owner wrote since\n" : "")
        if (CN == "" || CN == "none") U = U "- Slack: not set up\n"
        else { while ((getline l < PL) > 0) { p = l; sub(/^(not )?read — /, "", p); if (l ~ /^not read — /) { w = p; sub(/:.*/, "", p); if (index(w, ":")) sub(/^[^:]*:[ ]*/, "", w); else w = "no reason given"; NR_[p] = w } else delete NR_[p]; P[p] = 1 }
          k = split(CN, c, ","); if (DM == "on") c[++k] = "direct messages"; for (i = 1; i <= k; i++) { p = c[i]; sub(/^#/, "", p); q = (p in P) ? p : "#" p; if (!(q in P)) NR_[p] = "not read since the last look" }
          for (p in NR_) U = U "- Slack, " p ": " NR_[p] "\n"; if (DM != "on") U = U "- Slack, direct messages to the owner: not read, they are off in the setup\n" }
        U = "Not read:\n" (U == "" ? "- nothing: every place of the setup was read\n" : U); HD = "# What people wrote, since " SN "\n\n"; GH = "\n# GitHub\n" (UN != "" ? "\nNot read this time.\n" : no ? "" : "\nNothing new.\n")
        sz = length(HD U GH); nm = 0; for (i = 1; i <= no; i++) { HI[i] = "\n## " ((O[i] in H) ? H[O[i]] : "#" O[i]) "\n\n"; sz += length(HI[i]) + length(B[O[i]]); nm += length(O[i]) + 3 } if (C != "") sz += length(C) + 9
        f = 1; if (sz <= LIM) { printf "%s", HD U GH > TX; for (i = 1; i <= no; i++) printf "%s", HI[i] B[O[i]] > TX; if (C != "") printf "%s", "\n# Chat\n\n" C > TX }
        else { # room for the head, whose list of the others is known only after the cut: each item once, and for each file a line and the item it shares with the next
          ROOM = LIM - length(HD U GH) - nm - 300 - 100 * (int(3 * sz / LIM) + 2); P_[1] = ""; for (i = 1; i <= no; i++) unit_(HI[i], B[O[i]], "#" O[i]); if (no) GL = f; if (C != "") unit_("\n# Chat\n\n", C, "chat")
          for (i = 1; i <= f; i++) { t = (f == 1) ? "" : "Part " i " of " f ". Each part is read by itself, so what is asked here may be answered in another. The others hold:\n"; for (k = 1; k <= f; k++) if (k != i) t = t "- " fn(k) ": " W_[k] "\n"
            t = HD t (f == 1 ? "" : "\n") U ((i <= GL || (i == 1 && !no)) ? GH : "") P_[i]; k = SD "/" fn(i); printf "%s", t > k; close(k) } }
        if (!others && !CP && !open_) exit
        printf "# The owner\047s list as it stands\n\n%s", (I == "" ? "Nothing is on it.\n" : I) > LS
        print "look due — " (nt + 0) " on GitHub, " (chat + 0) " in chat" (f > 1 ? ", in " f " files" : "") ": " TX (f > 1 ? " to " fn(f) : "") }' "$L/r1" > "$L/say"; rm -f "$L/raw" "$L/r1"
    # nothing waits to be looked at: the mark moves. The words of the look that waits, unchanged: the same file; more: a new one in its place
    if [ ! -s "$L/say" ]; then rm -f "$L/say"; [ -z "$X" ] || rm -f "$S/$X.md" "$S/$X"-*.md; moved
    elif [ -n "$X" ] && cmp -s "$S/$X.md" "$S/$N.md" && cmp -s "$L/list-$X" "$L/list-$N"; then rm -f "$S/$N.md" "$L/list-$N"; sed "s#$S/$N\.md\$#$S/$X.md#" "$L/say"
    else [ -z "$X" ] || rm -f "$S/$X.md" "$S/$X"-*.md "$L/list-$X" "$L/answer-$X" "$L/answer-$X"-*; echo "$N" > "$L/due"; cat "$L/say"; fi ;;
  done) [ $# -eq 2 ] || die 'usage — sh checks/look.sh done <n>'; [ -n "$X" ] || die 'no look is due (round.sh read says when one is)'; [ "$2" = "$X" ] || die "not taken — $S/$X.md is what waits to be looked at now, not $2"
    # every answer first, each one missing or refused named; only then are they written, all of them, and the mark moves once
    PS=$(parts); B=''; for s in $PS; do w=$(chk "$s"); [ -n "$w" ] || continue; B=1; [ "$PS" = "$X" ] || w="$S/$s.md: $w"; echo "ViD look: not taken — $w" >&2; done; [ -z "$B" ] || exit 1
    mkdir -p .vid/next; touch "$LD"; : > "$L/an"; for s in $PS; do tr -d '\r' < "$L/answer-$s" | sed "s#^unread — #unread — $S/$s.md — #" | grep -E '^(waits|settled|unread) — ' >> "$L/an" || :; done
    while IFS= read -r l <&3; do k=${l%% — *}; r=${l#* — }; x=${r%% — *}; w=${r#* — }
      if [ "$k" = unread ]; then echo "unread $x — $w"; continue; fi
      # an item closed already, by another of these answers or by this one before a stop: said, and left as it is
      if [ "$k" = settled ] && ! awk -F'\t' -v b="$x" '$1 == b && $3 != "done" { f = 1 } END { exit !f }' "$BL"; then echo "known $x — $w"; continue; fi
      if [ "$k" = settled ]; then sh "$HERE/queue.sh" backlog set "$x" --state 'done' --note "$w" > "$L/o" || die "$x could not be closed"; echo "settled $x — $w"; continue; fi
      b=$(awk -F'\t' -v u="$x" '$1 == u { print $2; exit }' "$LD"); [ -z "$b" ] || { echo "known $b — $w"; continue; }   # an item once ever: a message changed since is said, the item left as it is
      b=$(sh "$HERE/queue.sh" backlog add "$w" --next "answer it: $x" --note "from the look, $x" | sed -n 's/^added //p'); [ -n "$b" ] || die 'the list was not written'
      printf '%s\t%s\t%s\n' "$x" "$b" "$(stamp)" >> "$LD"; echo "waits $b — $w"; done 3< "$L/an"
    moved ;;
  replied) [ $# -eq 2 ] || die 'usage — sh checks/look.sh replied <link>'; [ -s "$LD" ] || exit 0
    awk -F'\t' -v u="${2%%\?*}" -v BL="$BL" 'BEGIN { while ((getline l < BL) > 0) { split(l, x, "\t"); if (x[3] != "done") O[x[1]] = 1 } } { k = $1; sub(/\?.*/, "", k) } k == u && ($2 in O) { print $2 }' "$LD" | while IFS= read -r b; do sh "$HERE/queue.sh" backlog set "$b" --state 'done' --note 'answered there' > /dev/null < /dev/null; echo "settled $b"; done ;;
  *) die 'usage — sh checks/look.sh collect <newest update, or -> | done <n> | replied <link>' ;; esac
