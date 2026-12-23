# Purpose: selftest fixture — the evening of a deploy that failed on the release's own script (docs/specs/DEVAGENT-COMMS-DESIGN.md §10, part 6),
# for the comms-evening cases. Sourced once $T is made, after the case's fail(); it sources okay.sh. Env: CHECKS, T.
# ev_toy: te_toy's project, its stage rule at the home; the code's main holds the skeleton with release/check.sh, which fails; the skeleton's
#   ticket #1 is merged by a real pull request, its step closed and stage 0's first candidate passed, so the staging okay is the round's next act
# ev_code <branch> <role> <file> <content>: one commit on that branch of the dev clone, pushed, its message ending `Role: <role>`; EV_H the head
# hc <n> <line> <role>: a comment a DevAgent agent writes, in its role file's form: the line, then `by: <role>`
# rp <id> <file> <content>…: that report, pushed alone on its branch
# it: ViD's turn as /vid run takes it: round.sh step, then next, their lines in $T/out, then its wait; while that says `new`, for what ViD itself just
#   changed, once more. The step never says that nothing is left. The run has said the questions it was given, so no wait names one first (PT-14)
# mv_ dev <word> <n> | vid <what> | taken | owner <item>: who moves next. The dev side: dm.sh next names that issue so and nothing else, and ViD's wait
#   had nothing new. ViD: dm.sh next names no work, and ViD's wait finds something new; after `taken`, a message's, the wait may run its time, and ViD's next
#   step reads it. The owner: neither, and their list holds that item
. "$CHECKS/selftest/fixtures/okay.sh"
ev_toy() { te_toy "$T/toy"; mkdir -p checks "$T/dmw/tickets"; cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/
  DMS=$CHECKS/../devagent/dev-manager/dm.sh; DM_WORK=$T/dmw; export DM_WORK
  printf 'repo: owner/code\nlabels-prefix:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$DM_WORK" > "$DM_WORK/dm-note.txt"
  ( cd "$T/dev" && git pull -q origin main 2>/dev/null && git checkout -q -b ticket-1 )
  ev_code ticket-1 BU release/check.sh "echo 'the check read the page signed out'; exit 3"
  EV_P=$(gh pr create -R "$R" --head ticket-1 --base main --title 'The skeleton' --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's#.*/##')
  gh pr merge "$EV_P" -R "$R" --merge --match-head-commit "$EV_H" > /dev/null; EV_M=$(git --git-dir="$T/code.git" rev-parse main)
  tw_hand 'engines chromium firefox'; tw_hand 'row ROW-003 accepted'; tw_hand 'row ROW-004 accepted'
  mkdir -p .vid/decide; echo "$EV_P" >> .vid/decide/merged-prs; printf '%s\t1\t%s\t%s\n' "$EV_P" "$EV_H" "$EV_M" >> .vid/decide/merges; tw_close 1; tw_closed S01; ok_plant 0; }
ev_code() { ( cd "$T/dev" && git checkout -q "$1" && mkdir -p "$(dirname "$3")" && printf '%s\n' "$4" > "$3" && git add -A && g commit -qm "$(printf '%s\n\nRole: %s' "$3" "$2")" && git push -q origin "$1" 2>/dev/null ); EV_H=$(git -C "$T/dev" rev-parse "$1"); }
hc() { printf '%s\nby: %s\n' "$2" "$3" > "$T/c"; gh issue comment "$1" -R "$R" --body-file "$T/c" > /dev/null; }
rp() { _i=$1; shift; rm -rf "${T:?}/x"; mkdir -p "$T/x/$_i"; while [ $# -ge 2 ]; do printf '%s\n' "$2" > "$T/x/$_i/$1"; shift 2; done
  ( cd "$T/x" && git init -q && git add -A && g commit -qm "$_i" && git push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$_i" ); }
it() { : > "$T/o2"; _t=0; while :; do for _v in step next; do rd "$_v"; cat "$T/out" >> "$T/o2"; done; cp "$T/o2" "$T/out"; no '^nothing-left'; EV_W=$(wt "after ViD's turn"); _t=$((_t + 1)); [ "$EV_W" = new ] && [ "$_t" -lt 3 ] || break; done; }
wt() { rm -f .vid/decide/queue/unsaid; VID_WAIT_MAX=1 VID_WAIT_TICK=1 sh "$CHECKS/round.sh" wait > "$T/w1" 2>&1 || { cp "$T/w1" "$T/out"; fail "round.sh wait failed, $*"; }; tail -n 1 "$T/w1"; }
dmg() { sh "$DMS" next > "$T/dm" 2>&1 || { cp "$T/dm" "$T/out"; fail 'dm.sh next failed'; }; }
mv_() { _who=$1; dmg; grep -E '^(claim|work|merge|release|not-yet|left) ' "$T/dm" > "$T/dw" || :; [ "$_who" != vid ] || EV_W=$(wt "$2"); { echo "ViD's wait: $EV_W"; cat "$T/dm"; } > "$T/out"
  case $_who in dev) [ "$(cat "$T/dw")" = "$2 $3" ] && [ "$EV_W" = timeout ] || fail "not the dev side's turn, $2 $3" ;;
    vid) [ ! -s "$T/dw" ] && [ "$EV_W" = new ] || fail "not ViD's turn, $2" ;; taken) [ ! -s "$T/dw" ] || fail 'a message taken is still work' ;;
    owner) [ ! -s "$T/dw" ] && [ "$EV_W" = timeout ] || fail "not the owner's turn, $2"; sh "$CHECKS/queue.sh" sync > /dev/null 2>&1; grep -q "$2" .vid/decide/queue/items || fail "no open item of the owner's: $2" ;; esac; }
