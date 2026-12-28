#!/bin/sh
# Purpose: selftest case — a look with more than one agent can read (FIRST-LOOK-SPEC, checks/look.sh), on GitHub manual's toy and the fake gh
# (fixtures/accept.sh). A small look first: its file, its list and its line to the byte. Then a project that was stuck with one long file:
# several files, each within the limit in bytes, every link and every text once over all of them; an item in one file, one over the limit alone
# split and saying where it goes on; chat split too; each head says its part and what the others hold. While they wait, a new comment and a
# new chat message change nothing, and both are in the next look. The answers: all or none, the missing and the refused named by `done` and
# by the line said again; one no agent could read given up by the owner's word; the mark moved once. A stop before the mark moved: the same
# answers are taken again. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "look-parts: $*" >&2; cut -c1-300 "$T/out" 2>/dev/null | head -n 40 >&2; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; F=$FAKEGH; S=.vid/round/said; L=.vid/round/look; MK=.vid/next/look; BL=.vid/decide/queue/backlog; NOW0=$(date +%s); LIM=240000
at() { date -u -r $((NOW0 - $1)) '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$((NOW0 - $1))" '+%Y-%m-%dT%H:%M:%SZ'; }
# say <issues|prs> <n> <who> <seconds ago> <file>: a comment, the item dated with it; its link in $U, its words kept in $T/in as the files should give them
say() { _d=$F/$1/$2; mkdir -p "$_d/comments" "$_d/cby" "$_d/cat"; _k=$(($(ls "$_d/comments" | sort -n | tail -n 1) + 1)); cp "$5" "$_d/comments/$_k"; echo "$3" > "$_d/cby/$_k"; at "$4" > "$_d/cat/$_k"; at "$4" > "$_d/updated"; keep "$(at "$4")" "$3" "$(link "$1" "$2" "$_k")" "$5"; }
link() { echo "https://github.com/owner/code/$([ "$1" = prs ] && echo pull || echo issues)/$2#issuecomment-$(($2 * 1000 + $3))"; }
keep() { printf -- '- %s, %s, %s\n' "$1" "$2" "$3" >> "$T/in"; sed 's/^/    /' "$4" >> "$T/in"; }
txt() { awk -v n="$1" -v w="$2" -v l="$3" 'BEGIN { for (i = 1; i <= n; i++) print w " " i ": " l }' > "$T/w"; }   # txt <lines> <mark> <words>
rd() { RC=0; sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$1: the read exited $RC"; LN=$(grep '^look due' "$T/out") || LN=''; }
dn() { RC=0; sh "$CHECKS/look.sh" done "$1" > "$T/out" 2>&1 || RC=$?; }
for _d in "$F"/issues/* "$F"/prs/*; do [ ! -d "$_d" ] || at 900000 > "$_d/updated"; done; SB=$(gh_issue 'A part'); echo "$AC_N" > "$F/issues/$SB/parent"; at 900000 > "$F/issues/$SB/updated"
ac_unit t-1 "$(printf 'ticket: #%s\n\nDecisions: none' "$AC_N")"; at 900000 > "$F/prs/$AC_P/updated"; at 2000000 > "$F/prs/$AC_P/created"

# 1. a small look, to the byte as it was before there were parts
mkdir -p .vid/next "$L"; at 800000 > "$MK"; echo 'Which page first — the überblick?' > "$T/w"; say issues "$AC_N" ana 700 "$T/w"; A1=$(link issues "$AC_N" 1); echo 'The second.' > "$T/w"; say issues "$AC_N" toy 690 "$T/w"
printf -- '- %s, #team, Ben, https://acme-test.slack.com/archives/C0TEAM001/p1\n    When is it out?\n' "$(at 600)" > "$L/chat"; rd small
{ printf '# What people wrote, since %s\n\nNot read:\n- Slack: not set up\n\n# GitHub\n\n## issue #%s: Step S02 (open, ViD'"'"'s ticket, made by the owner)\n\n' "$(at 800000)" "$AC_N"
  printf -- '- %s, ana, %s\n    Which page first — the überblick?\n- %s, the owner, %s\n    The second.\n' "$(at 700)" "$A1" "$(at 690)" "$(link issues "$AC_N" 2)"
  printf '\n# Chat\n\n- %s, #team, Ben, https://acme-test.slack.com/archives/C0TEAM001/p1\n    When is it out?\n' "$(at 600)"; } > "$T/want"
cmp "$T/want" "$S/1.md" > "$T/out" 2>&1 || { diff "$T/want" "$S/1.md" > "$T/out" || :; fail 'a small look is not written as it was'; }
[ "$LN" = "look due — 2 on GitHub, 1 in chat: $S/1.md" ] || { echo "$LN" > "$T/out"; fail 'the line of a small look is not as it was'; }
{ printf '# The owner'"'"'s list as it stands\n\n'; awk -F'\t' '$3 != "done" { print "- " $1 ", " $3 ": " $5; n++ } END { if (!n) print "Nothing is on it." }' "$BL" 2>/dev/null || echo 'Nothing is on it.'; } | cmp - "$L/list-1" > "$T/out" 2>&1 || fail 'the list of a small look is not as it was'
echo "waits — $A1 — Ana asks which page comes first" > "$L/answer-1"; dn 1; [ "$RC" = 0 ] || fail 'the answer to a small look is refused'; B1=$(awk -F'\t' -v l="$A1" '$1 == l { print $2 }' .vid/next/looked); [ -n "$B1" ] || fail 'its entry is not on the list'

# 2. the stuck project: no mark, and one long file from before. A ticket over the limit alone, words of two-byte letters, small ones, long chat
rm -f "$MK"; : > "$T/in"; rm -rf "$F/issues/$AC_N/comments" "$F/issues/$AC_N/cby" "$F/issues/$AC_N/cat"; mkdir -p "$L"; echo 1 > "$L/due"; txt 5000 old 'one long file that no agent could read, written anew at each call'; cp "$T/w" "$S/1.md"; echo x > "$L/list-1"
for i in 1 2 3 4 5; do txt 900 "ticket-$i" 'what an automated report says of it, a line like many others'; say issues "$AC_N" ana $((5000 - i * 10)) "$T/w"; done
for i in 1 2 3; do txt 700 "part-$i" 'ααααααααααααααααααααααααααααααααααααα'; say issues "$SB" ben $((4000 - i * 10)) "$T/w"; done; [ "$(wc -m < "$T/w" 2>/dev/null)" -lt 70000 ] || fail 'the texts are longer than GitHub takes'
for i in 1 2 3 4; do echo "Short question $i?" > "$T/w"; say prs "$AC_P" ben $((3000 - i * 10)) "$T/w"; done
: > "$L/chat"; for i in 1 2 3 4 5; do txt 900 "chat-$i" 'what was said in the channel, a line like many others in it'; u=https://acme-test.slack.com/archives/C0TEAM001/q$i; { echo "- $(at $((2000 - i))), #team, Ben, $u"; sed 's/^/    /' "$T/w"; } >> "$L/chat"; keep "$(at $((2000 - i)))" '#team, Ben' "$u" "$T/w"; done
rd stuck; FN=$(printf '%s\n' "$LN" | sed -n 's/^look due — 12 on GitHub, 5 in chat, in \([0-9]*\) files: \.vid\/round\/said\/2\.md to 2-\([0-9]*\)\.md$/\1 \2/p'); [ -n "$FN" ] && [ "${FN% *}" = "${FN#* }" ] || { printf '%s\n' "$LN" > "$T/out"; wc -c "$S"/*.md >> "$T/out"; fail 'the words over the limit are not several files, or their line does not say so'; }
FN=${FN% *}; [ "$FN" -ge 3 ] && [ ! -e "$S/1.md" ] && [ ! -e "$S/2-$((FN + 1)).md" ] && [ ! -e "$L/list-1" ] && [ -s "$L/list-2" ] || fail 'the long file is still there, or the files are not those the line names'
ALL="2"; i=2; while [ $i -le "$FN" ]; do ALL="$ALL 2-$i"; i=$((i + 1)); done; : > "$T/got"
i=0; for s in $ALL; do i=$((i + 1)); f=$S/$s.md; [ "$(wc -c < "$f")" -le $LIM ] || { wc -c "$S"/*.md > "$T/out"; fail "$s.md is over the limit"; }
  grep -q "^Part $i of $FN\." "$f" && grep -qx 'Not read:' "$f" && grep -q 'this is the first look\|GitHub before' "$f" || { head -n 20 "$f" > "$T/out"; fail "the head of $s.md does not say its part, or what was not read"; }
  for o in $ALL; do if [ "$o" = "$s" ]; then ! grep -q "^- $o\.md: " "$f" || fail "$s.md names itself among the others"; else grep -q "^- $o\.md: " "$f" || { head -n 20 "$f" > "$T/out"; fail "$s.md does not say what $o.md holds"; }; fi; done
  awk '/^- [0-9-]*T[0-9:]*Z, / { on = 1 } /^    / && on { print; next } /^- [0-9-]*T[0-9:]*Z, / { print; next } { on = 0 }' "$f" >> "$T/got"; done
sed 's/^\(- [^,]*, \)toy, /\1the owner, /' "$T/in" > "$T/want"; cmp "$T/want" "$T/got" > "$T/out" 2>&1 || { diff "$T/want" "$T/got" | cut -c1-160 | head -n 20 > "$T/out"; fail 'over all files a link or a text is missing, is there twice or is changed'; }
# an item in one file, but the one over the limit alone, which says where it goes on
hs() { grep -l "^## .* #$1: " "$S"/2*.md | wc -l | tr -d ' '; }; [ "$(hs "$SB")" = 1 ] && [ "$(hs "$AC_P")" = 1 ] || fail 'an issue or pull request under the limit is split'
[ "$(hs "$AC_N")" -ge 2 ] || fail 'the item over the limit is not split'; a=$(grep -l "^## .* #$AC_N: " "$S"/2.md "$S"/2-*.md | sed 's#.*/##' | head -n 2 | tr '\n' ' '); a1=${a%% *}; a2=${a#* }; a2=${a2%% *}
grep -qxF "(It goes on in $a2.)" "$S/$a1" && grep -qxF "(It began in $a1.)" "$S/$a2" && grep -q "^- $a2: .*#$AC_N" "$S/$a1" || fail 'a split item does not say where it goes on, or where it began'
[ "$(grep -l '^# Chat$' "$S"/2*.md | wc -l | tr -d ' ')" -ge 2 ] && grep -q '^- 2-[0-9]*\.md: .*chat$' "$S/2.md" || fail 'chat over the limit is not split, or not named'

# 3. what comes while they wait: nothing changes
ck() { for s in $ALL; do cksum < "$S/$s.md"; done; cat "$L/list-2" "$L/to" "$L/cn"; }; ck > "$T/ck"
echo 'And this, while you read?' > "$T/w"; say issues "$SB" ana 200 "$T/w"; NW=$(link issues "$SB" 4); printf -- '- %s, #team, Ben, https://acme-test.slack.com/archives/C0TEAM001/late\n    Said while they read\n' "$(at 190)" >> "$L/chat"
: > "$F/log"; rd waiting; ck | cmp -s - "$T/ck" && [ "$(cat "$L/due")" = 2 ] && ! grep -q 'issues/comments?since' "$F/log" || fail 'what came while the files wait changed them, or was read'
for s in $ALL; do case " ${LN#* — still to read: } " in *" $s.md"[\ ,\;]*) ;; *) fail "the line said again does not name $s.md" ;; esac; done
# all or none: one missing, one refused
LA="2-$FN"; M0=$(cat "$MK" 2>/dev/null || echo none); cp "$BL" "$T/bl"; for s in $ALL; do echo nothing > "$L/answer-$s"; done; rm "$L/answer-$LA"; Q=$(link prs "$AC_P" 1); W=$(grep -lF -- "$Q" "$S"/2*.md | head -n 1); W=${W##*/}; W=${W%.md}
printf 'settled — %s — answered on the ticket\n' "$B1" > "$L/answer-2"; printf 'waits — https://github.com/owner/code/issues/1#nowhere — a thing\n' > "$L/answer-2-2"
dn 2; [ "$RC" = 1 ] && grep -qF "$S/$LA.md" "$T/out" && grep -qF "$S/2-2.md: a link that is not in the words" "$T/out" && [ "$(grep -c 'not taken' "$T/out")" = 2 ] || fail 'the missing answer and the refused one are not both named, or others are'
cmp -s "$BL" "$T/bl" && [ "$(cat "$MK" 2>/dev/null || echo none)" = "$M0" ] || fail 'a part of the answers was taken'
rd named; [ "${LN#* — still to read: }" = "2-2.md, $LA.md; what came since is for the next look" ] || { printf '%s\n' "$LN" > "$T/out"; fail 'the line said again does not name the two files that need an agent, alone'; }
# put right; the other one no agent could read, given up on the owner's word. Two agents settle one item
echo nothing > "$L/answer-2-2"; [ "$W" != 2 ] || fail 'the small questions stand in the first file'; { echo "waits — $Q — Ben asks a short question"; echo "settled — $B1 — answered"; } > "$L/answer-$W"
printf 'unread — the agent stopped each time\nnothing\n' > "$L/answer-$LA"; dn 2; [ "$RC" = 1 ] && cmp -s "$BL" "$T/bl" || fail 'a file given up holds other lines, and is taken'
echo 'unread — the agent stopped each time' > "$L/answer-$LA"; [ "$W" != "$LA" ] || fail 'the small questions stand in the last file'; cp -R "$L" "$T/L"; dn 2
[ "$RC" = 0 ] && grep -qx "settled $B1 — answered on the ticket" "$T/out" && grep -qx "known $B1 — answered" "$T/out" && grep -q '^waits B' "$T/out" && grep -qxF "unread $S/$LA.md — the agent stopped each time" "$T/out" && [ -s "$MK" ] || fail 'right answers are not taken, or the file not read is not said'
# stopped before the mark moved: the same answers again
rm -rf "$L"; cp -R "$T/L" "$L"; rm -f "$MK"; dn 2; [ "$RC" = 0 ] && ! grep -q '^waits\|^settled' "$T/out" && [ "$(grep -c "^known $B1 " "$T/out")" = 2 ] && [ -s "$MK" ] && [ "$(awk -F'\t' '/Ben asks a short question/' "$BL" | grep -c .)" = 1 ] || fail 'after a stop before the mark moved the same answers are refused, or are on the list twice'
[ -s "$L/chat" ] && [ ! -e "$L/due" ] || fail 'chat that came while the files waited is lost, or the look is not done'
# the next look: what came meanwhile, and no more
rd next; [ "$LN" = "look due — 1 on GitHub, 1 in chat: $S/3.md" ] && grep -qF "$NW" "$S/3.md" && grep -q 'Said while they read' "$S/3.md" || { printf '%s\n' "$LN" > "$T/out"; fail 'what came while the files waited is not the next look, or more is'; }
echo nothing > "$L/answer-3"; dn 3; [ "$RC" = 0 ] || fail 'the next look is not taken'; rd quiet; [ -z "$LN" ] && [ ! -d "$L" ] || fail 'a quiet read asks for a look'
# chat alone over the limit: GitHub is said once, in the first file
mkdir -p "$L"; for i in 1 2 3 4 5; do txt 900 "more-$i" 'what was said in the channel, a line like many others in it'; { echo "- $(at 100), #team, Ben, https://acme-test.slack.com/archives/C0TEAM001/r$i"; sed 's/^/    /' "$T/w"; } >> "$L/chat"; done
sh "$CHECKS/look.sh" collect "$(at 900000)" > "$T/out" 2>&1 || fail 'chat alone could not be put together'; grep -q "^look due — 0 on GitHub, 5 in chat, in 2 files: $S/4\.md to 4-2\.md\$" "$T/out" && grep -qx 'Nothing new.' "$S/4.md" && ! grep -qx '# GitHub' "$S/4-2.md" && grep -qx '# Chat' "$S/4-2.md" || fail 'chat alone over the limit is not two files, or GitHub is not said once'
echo 'look-parts: ok'
