# Purpose: selftest fixture — ViD's messages (checks/tell.sh) on the ticket writer's toy and the fake gh. Sourced once $T is made (Env:
# CHECKS, T, fail()); it sources tw-toy.sh.
# te_toy <dir>: GitHub auto's toy there, entered, the run's stage open, the lock taken, the skeleton ticket published as #1, one step made.
#   TL the script, LG its log, R the code repository, G the fake's folder, TB a tab
# te_manual: the same project in GitHub manual (github-mode manual, .vid/tw/applied the spec's commit)
# rd <verb> …: round.sh, its output in $T/out, a failure the case's. tl <verb> …: tell.sh, its output in $T/out, its exit in RC; tl_ok the
#   same, a failure the case's
# mk <title> <label or ->: an issue made, its number printed, a labelled one ViD's own ask, on record in the log. say <n> <first line>: a comment on it, its second line `by: DM`
# words <text>: $T/w, the words of a message. last <n>: the newest comment on #<n>; ncom <n>: how many it has. labs <n>: its labels, sorted
# ago <minutes>: the UTC time then. back <k> <event> <minutes>: that event's line of message <k> in the log moved to then
# gl: how many calls of gh the fake has served; list: the panel's list made again
. "$CHECKS/selftest/fixtures/tw-toy.sh"
te_toy() { HOME=$T/home; export HOME; mkdir -p "$HOME"; tw_toy "$1"; TL=$CHECKS/tell.sh; LG=.vid/tell/log; R=owner/code; G=$T/gh; TB=$(printf '\t'); PX=''
  sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'
  sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'; tw_ready || fail 'the steps were not made ready'
  rd next; grep -q '^published 1$' "$T/out" || fail 'the skeleton ticket was not published'; rd step; }
te_manual() { printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied
  # with stage 1's tickets out, its other planned rows, in no ticket here, settled: in GitHub manual each would keep the stage waiting
  ! grep -q '^published .* step=S0[234] ' .vid/tw/log 2> /dev/null || sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row" && $3 ~ /^S0[234]$/ { print $2 }' | while read -r r; do grep -q "^row $r " .vid/tw/handed || tw_hand "row $r paid"; done; }
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 exited $RC"; }
tl() { RC=0; sh "$TL" "$@" > "$T/out" 2>&1 || RC=$?; }
tl_ok() { tl "$@"; [ "$RC" = 0 ] || fail "tell.sh $* exited $RC"; }
mk() { if [ "$2" = - ]; then gh issue create -R "$R" --title "$1" --body x | sed 's/.*\///'; return; fi; _mn=$(gh issue create -R "$R" --title "$1" --body x --label "$PX$2" | sed 's/.*\///')
  printf 'asked %s %s stage=1 commit=0000000 at=2026-11-03T09:00:00Z\n' "$_mn" "$2" >> .vid/tw/log; echo "$_mn"; }
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R "$R" --body-file "$T/c" > /dev/null; }
words() { printf '%s\n' "$1" > "$T/w"; }
last() { cat "$G/issues/$1/comments/$(ls "$G/issues/$1/comments" | sort -n | tail -n 1)"; }
ncom() { ls "$G/issues/$1/comments" 2>/dev/null | grep -c . || true; }
labs() { sort "$G/issues/$1/labels" 2>/dev/null | paste -sd ' ' - || true; }
ago() { _e=$(($(date +%s) - $1 * 60)); date -u -r "$_e" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$_e" '+%Y-%m-%dT%H:%M:%SZ'; }
back() { awk -v k="$1" -v e="$2" -v a="at=$(ago "$3")" '$1 == e && $2 == k { for (i = 3; i <= NF; i++) if ($i ~ /^at=/) $i = a } { print }' "$LG" > "$T/lg" && cat "$T/lg" > "$LG"; grep -q "^$2 $1 .*at=$(ago "$3" | cut -c1-14)" "$LG" || fail "no $2 line of message $1 to move back"; }
gl() { grep -c '^gh ' "$G/log" || true; }
list() { sh "$CHECKS/next-page.sh" write > "$T/out" 2>&1 || fail 'next-page.sh write failed'; }
