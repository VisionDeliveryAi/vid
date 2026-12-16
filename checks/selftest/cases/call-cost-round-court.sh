#!/bin/sh
# Purpose: selftest case — GitHub auto's round's equivalence court (call-cost design §10.3, §4.4, §8.2; part 8). Two chains of GitHub
# auto rounds (round.sh step and next, as /vid run runs them) each run twice from the same copy at the same path, under one fixed
# clock: once with the round's folder and the call's derived parts off (VIDD_OFF: no folder, every part worked out), once on.
# Every line each round prints and every record after it (each file under .vid/ but the lock folders, the fake GitHub's issues and
# pull requests, the refs of the git repositories the project holds) are byte-equal between the two. The first chain, on the ticket
# writer's toy: a publish (S01), a round with nothing new, an ask decided (accepted, with its reports and grade), a merge (S01's
# close owed), the step's close asked, its run reported green and the close decided, the next publishes (S02, S03), a plan change
# planning S03 again as S07 and the next withdrawing S03's ticket, and a last round. The second, on the closes' toy (stage 1's
# tickets merged): a step, and the next asking the stages' closes. The on side used its folder: fewer `gh auth status` calls. Env: CHECKS.
# selftest-reads: the files checks/lib.sh, checks/round.sh, checks/plan.sh, checks/writer.sh, checks/github.sh — the scripts whose round folder and parts it compares
# selftest-limit: 1800 s
set -eu
TOP=$(mktemp -d); trap 'rm -rf "$TOP"' EXIT
unset VIDD_OFF VIDM_OFF VIDM_DIR VID_COUNT_D VID_CALLER VID_CALL_DIR VID_WRITER_AT VID_WRITER_CLOSED CLAUDE_CODE_SESSION_ID 2>/dev/null || :
fail() { echo "call-cost-round-court: $*" >&2; exit 1; }
# the fixed clock: date gives 2026-12-10T09:00:00Z unless asked for another time; git's commits are dated the same
mkdir -p "$TOP/clock"; cat > "$TOP/clock/date" <<'EOF'
#!/bin/sh
for a; do case $a in -j|-r|-d|-f|--date*|-v*) exec /bin/date "$@" ;; esac; done
if /bin/date -r 0 > /dev/null 2>&1; then exec /bin/date -r 1796893200 "$@"; else exec /bin/date -d @1796893200 "$@"; fi
EOF
# and the random bytes fixed too: od reading /dev/urandom (an admission's refused event names its attempt by 4 random hex digits)
cat > "$TOP/clock/od" <<'EOF'
#!/bin/sh
for a; do [ "$a" != /dev/urandom ] || { echo ' 5a 5a'; exit 0; }; done
exec /usr/bin/od "$@"
EOF
chmod +x "$TOP/clock/date" "$TOP/clock/od"; [ -x /bin/date ] && [ -x /usr/bin/od ] || fail 'no /bin/date or /usr/bin/od to fix the clock and the random bytes with'
GIT_COMMITTER_DATE='2026-12-10T09:00:00Z'; GIT_AUTHOR_DATE='2026-12-10T09:00:00Z'; GIT_CONFIG_GLOBAL=/dev/null
export GIT_COMMITTER_DATE GIT_AUTHOR_DATE GIT_CONFIG_GLOBAL
# git packs with several threads, whose split of the work can change a bundle's bytes (about 1 in 120 of the toy's): one thread, so the saved
# project (github.sh state-save's home.bundle) and the commit that holds it are the same for the same records
GIT_CONFIG_COUNT=1; GIT_CONFIG_KEY_0=pack.threads; GIT_CONFIG_VALUE_0=1; export GIT_CONFIG_COUNT GIT_CONFIG_KEY_0 GIT_CONFIG_VALUE_0
W=$TOP/w
# the toys, each made once and copied for each side
( T=$W/t; HOME=$W/home; mkdir -p "$T" "$HOME"; export T HOME; PATH="$TOP/clock:$PATH"; export PATH
  . "$CHECKS/selftest/fixtures/tw-toy.sh"; fail() { echo "$*" >&2; exit 1; }
  tw_toy "$W/toy" > "$TOP/gen.out" 2>&1; GS=$CHECKS/github.sh
  sh "$GS" spec-setup >> "$TOP/gen.out" 2>&1 && sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29' && sh "$GS" lock-take t >> "$TOP/gen.out" 2>&1 || exit 1
  tw_hand 'candidate 1'; tw_hand 'engines alpha'; printf 'close-chunk-minutes: 20\nclose-wait-minutes: 600\n' >> .vid/tw/settings; tw_ready ) || { tail -n 20 "$TOP/gen.out" >&2; fail 'the writer'"'"'s toy could not be made'; }
( T=$W/t2; HOME=$W/home; mkdir -p "$T" "$HOME"; export T HOME; PATH="$TOP/clock:$PATH"; export PATH
  . "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"; fail() { echo "$*" >&2; exit 1; }; . "$CHECKS/selftest/fixtures/closes.sh"
  CL_NOASK=1 cl_toy > "$TOP/gen2.out" 2>&1 || exit 1; mv "$T/toy" "$W/toy2"; cd "$W/toy2"
  sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29' && sh "$GS" lock-take t >> "$TOP/gen2.out" 2>&1 ) || { tail -n 20 "$TOP/gen2.out" >&2; fail 'the closes'"'"' toy could not be made'; }
cp -Rp "$W" "$TOP/s0"
# rec <file>: the records as they stand; the change probe's kept item without the pid the fake GitHub puts after an update time (`#<pid>`)
rec() { { find .vid "$FAKEGH/issues" "$FAKEGH/prs" -type f 2>/dev/null | LC_ALL=C grep -Ev '\.lock(\.steal)?(/|$)|/objects/|/logs/|/index$' | LC_ALL=C sort | while IFS= read -r f; do case $f in .vid/round/probe) sed 's/#[0-9]*$//' "$f" > "$TOP/pr"; c=$(cksum < "$TOP/pr") ;; *) c=$(cksum < "$f") ;; esac; printf '%s %s\n' "$f" "$c"; done
    for g in $(find . "$T" -name HEAD -path '*.git/HEAD' 2>/dev/null | LC_ALL=C sort) .git/HEAD; do echo "refs ${g%/HEAD}"; git --git-dir="${g%/HEAD}" for-each-ref --format='%(objectname) %(refname)' 2>/dev/null || :; done; } > "$1"; }
# rd <name> <step|next>: one round's part, its lines and exit, then the records, in $R/<k>.<name>
rd() { K=$((K + 1)); RC=0; sh "$CHECKS/round.sh" "$2" > "$R/$K.$1" 2>&1 || RC=$?; echo "rc $RC" >> "$R/$K.$1"; rec "$R/$K.$1.rec"; }
chain() ( R=$1; mkdir -p "$R"; T=$W/t; HOME=$W/home; export T HOME
  PATH="$TOP/clock:$T/bin:$PATH"; FAKEGH=$T/gh; export PATH FAKEGH; cd "$W/toy"; K=0; GR=owner/code
  . "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"; fail() { echo "$*" >&2; exit 1; }
  send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
  rep() { Q=$1; H=$2; shift 2; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"; rr_put "$Q" cases-alpha.xml "$(rr_cases "$@")"; send "$Q"; }
  : > "$FAKEGH/log"
  rd publish next; rd nothing-new step
  # an ask, decided: the ticket's branch, its pull request, its report (a fault proof) and grade, then `vid: decide`
  Wd=$T/w; git clone -q "$T/code.git" "$Wd" 2>/dev/null; git -C "$Wd" checkout -q -B ticket-1 origin/main 2>/dev/null; git -C "$Wd" -c user.name=a -c user.email=a@b commit -q --allow-empty -m ticket-1
  git -C "$Wd" push -q -f origin ticket-1; H=$(git -C "$Wd" rev-parse HEAD); h=$(printf %s "$H" | cut -c1-12)
  P=$(gh pr create -R $GR --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///'); mkdir -p "$T/r"
  rr_put "pr-$P-$h-1" faults/ROW-003/cases-alpha.xml "$(rr_cases ROW-003=fail:gone)"; rep "pr-$P-$h-1" "$H" ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass
  rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"
  printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $GR --body-file "$T/c" > /dev/null; rd ask-decided step
  # the merge; the step's close asked, reported green, decided
  gh pr ready "$P" -R $GR; gh pr merge "$P" -R $GR --merge --match-head-commit "$H" --body 'Role: MR' > /dev/null; rd merge step
  rd close-asked next; N=$(sed -n 's/^asked \([0-9]*\) close S01$/\1/p' "$R/$K.close-asked"); [ -n "$N" ] || fail 'no close asked'; M=$(sed -n 's/^commit\t//p' .vid/decide/close/S01/1/ask)
  Q=req-$N-p1c1-1; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s' "$M")"; rr_put "$Q" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "$Q"
  printf 'vid: reported p1c1-1\nby: TM\n' > "$T/c"; gh issue comment "$N" -R $GR --body-file "$T/c" > /dev/null; rd close-decided step
  rd publish-two next
  # a plan change plans S03 again as S07: the next withdraws S03's ticket
  pt_rs 's/^step S03 | name: the footer, unsubscribe and the mail provider/step S07 | name: the footer, the unsubscribe and the mail provider/'; pt_rs 's/builds-on: S02 S03/builds-on: S02 S07/'
  sh "$CHECKS/plan.sh" change other 'S03 planned again as S07' --trigger scope-change --evidence step:S03 --expect 'S07 goes out instead' > "$T/o" 2>&1 || fail 'the plan change was refused'
  tw_ready || fail 'S07 could not be made ready'; rd withdraw next; rd last step
  grep -c '^gh auth status' "$FAKEGH/log" > "$R/auth" || :
  # the closes' toy: a step, and the next asking the stages' closes
  T=$W/t2; FAKEGH=$T/gh; PATH="$TOP/clock:$T/bin:$PATH"; export T FAKEGH PATH; cd "$W/toy2"; rd stages-step step; rd stages-asked next; rd stages-last step )
( VIDD_OFF=1; export VIDD_OFF; chain "$TOP/off" ) || fail 'the chain with the folder and parts off failed'
rm -rf "$W"; cp -Rp "$TOP/s0" "$W"
chain "$TOP/on" || fail 'the chain with the folder and parts on failed'
# the court: every round's lines and records equal, one by one
for f in $(cd "$TOP/off" && ls | grep -v '^auth$' | LC_ALL=C sort -n); do [ -f "$TOP/on/$f" ] || fail "the on side has no $f"
  cmp -s "$TOP/off/$f" "$TOP/on/$f" || { diff "$TOP/off/$f" "$TOP/on/$f" | head -n 20 >&2; fail "round ${f#*.}: the folder on differs from the folder off (above, < off, > on)"; }; done
[ "$(ls "$TOP/off" | grep -c .)" = "$(ls "$TOP/on" | grep -c .)" ] || fail 'the two sides ran a different number of rounds'
# the chain did what it names (alike on both sides)
o() { grep -q -- "$2" "$TOP/on/"*".$1" || fail "$1: no line $2"; }
o publish '^published 1$'; o ask-decided '^decided [0-9]* [0-9a-f]* ticket: accepted$'; o merge '^merged [0-9]*$'; o merge '^close S01$'; o close-asked '^asked [0-9]* close S01$'
o close-decided '^closed S01$'; o publish-two '^published 5$'; o withdraw '^withdrawn 5$'; o stages-asked '^asked [0-9]* close stage-1$'
for f in "$TOP/on/"*; do case $f in *.rec|*/auth) continue ;; esac; grep -qx 'rc 0' "$f" || fail "${f##*/} did not exit 0"; done
# the on side used its folder: the sign-in checked fewer times
[ "$(cat "$TOP/on/auth")" -lt "$(cat "$TOP/off/auth")" ] || fail "the folder on checked the sign-in $(cat "$TOP/on/auth") times, off $(cat "$TOP/off/auth")"
echo "call-cost-round-court: ok ($(ls "$TOP/on" | grep -v '\.rec$' | grep -vc '^auth$') rounds; gh auth status off $(cat "$TOP/off/auth"), on $(cat "$TOP/on/auth"))"
