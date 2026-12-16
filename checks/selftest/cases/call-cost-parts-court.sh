#!/bin/sh
# Purpose: selftest case — the call's derived parts' equivalence court (call-cost design §10.3, §4.3; part 6). A GitHub manual
# project is generated (fixtures/call-cost.sh, cc_size 1) and one chain of calls runs on it twice from the same copy at the same
# path, under one fixed clock: once with the call's derived parts and the spec model's keep off (VIDD_OFF, VIDM_OFF), once on. Every
# line each call's parts print (the connect, own work, the read, the lines, the moves, the sort's scripted parts, the end) and every
# record after each step (each file under .vid/ but the lock folders, the fake GitHub's issues and pull requests, the refs of the
# git repositories the project holds) are byte-equal between the two. The chain: a call with nothing new, twice; a call after a team
# comment; an amendment (a recorded plan change, its listing, the amend move); a two-move call (two team-change moves after the team
# took two tests off a ticket); the own-work move, and the call after it; the engines move; an ask decided (round.sh accept, outside);
# a withdrawal and a reopening (github.sh tw-hand, as /vid:vid-tickets runs them); a publish move; a step's close and a stage's end
# (close.sh step and stage); a spec change in the working tree and at HEAD; the re-plan's analysis move; the spec at the applied
# commit. Then a second chain the same way on the form fixture's toy (S02 posted, ROW-012 reworded and committed): the listing (a
# proposal due), the own proposal made and applied (implement-replan twice, never `no proposal is ready`), and the call after it.
# The on side keeps and reuses (a call of its own: the lines a second time reused, the log `reused lines`). Env: CHECKS.
# selftest-reads: the files checks/lib.sh, checks/next.sh, checks/writer.sh, checks/replan.sh, checks/queue.sh, checks/next-page.sh, checks/connect.sh, checks/plan.sh, checks/planner.sh — the scripts whose derived parts it compares
# selftest-limit: 3600 s
set -eu
TOP=$(mktemp -d); trap 'rm -rf "$TOP"' EXIT
unset VIDD_OFF VIDM_OFF VIDM_DIR VID_COUNT_D VID_CALLER VID_WRITER_AT VID_WRITER_CLOSED CLAUDE_CODE_SESSION_ID 2>/dev/null || :
fail() { echo "call-cost-parts-court: $*" >&2; exit 1; }
# the fixed clock: date gives 2026-12-10T09:00:00Z unless asked for another time; git's commits are dated the same
mkdir -p "$TOP/clock"; cat > "$TOP/clock/date" <<'EOF'
#!/bin/sh
for a; do case $a in -j|-r|-d|-f|--date*|-v*) exec /bin/date "$@" ;; esac; done
if /bin/date -r 0 > /dev/null 2>&1; then exec /bin/date -r 1796893200 "$@"; else exec /bin/date -d @1796893200 "$@"; fi
EOF
chmod +x "$TOP/clock/date"; [ -x /bin/date ] || fail 'no /bin/date to fix the clock with'
GIT_COMMITTER_DATE='2026-12-10T09:00:00Z'; GIT_AUTHOR_DATE='2026-12-10T09:00:00Z'; GIT_CONFIG_GLOBAL=/dev/null
export GIT_COMMITTER_DATE GIT_AUTHOR_DATE GIT_CONFIG_GLOBAL
# git packs with several threads, whose split of the work can change a bundle's bytes (about 1 in 120 of the toy's): one thread, so the saved
# project (github.sh state-save's home.bundle) and the commit that holds it are the same for the same records
GIT_CONFIG_COUNT=1; GIT_CONFIG_KEY_0=pack.threads; GIT_CONFIG_VALUE_0=1; export GIT_CONFIG_COUNT GIT_CONFIG_KEY_0 GIT_CONFIG_VALUE_0
W=$TOP/w
gen() ( T=$W/t; HOME=$W/home; mkdir -p "$T" "$HOME"; export T HOME; PATH="$TOP/clock:$PATH"; export PATH
  . "$CHECKS/selftest/fixtures/call-cost.sh"; cc_size 1; cc_gen "$W/proj" > "$TOP/gen.out" 2>&1 )
gen || { tail -n 20 "$TOP/gen.out" >&2; fail 'the project could not be generated'; }
cp -Rp "$W" "$TOP/s0"
# chain <out folder>: the chain on $W, each step's lines and records in <out folder>/<k>.<step>
chain() ( R=$1; mkdir -p "$R"; T=$W/t; HOME=$W/home; export T HOME; CLAUDE_CODE_SESSION_ID=call-cost; export CLAUDE_CODE_SESSION_ID
  . "$CHECKS/selftest/fixtures/call-cost.sh"; PATH="$TOP/clock:$T/bin:$PATH"; FAKEGH=$T/gh; export PATH FAKEGH; cd "$W/proj"
  CC_NOCOUNT=1; CC_TABLE=/dev/null; export CC_NOCOUNT CC_TABLE; K=0; printf 'none\n' > "$T/none"
  # rec <step>: the records as they stand
  rec() { { find .vid "$FAKEGH/issues" "$FAKEGH/prs" -type f 2>/dev/null | LC_ALL=C grep -Ev '\.lock(\.steal)?(/|$)|/objects/|/logs/|/index$' | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$f" "$(cksum < "$f")"; done
      for g in $(find . "$T" -name HEAD -path '*.git/HEAD' 2>/dev/null | LC_ALL=C sort) .git/HEAD; do echo "refs ${g%/HEAD}"; git --git-dir="${g%/HEAD}" for-each-ref --format='%(objectname) %(refname)' 2>/dev/null || :; done; } > "$1"; }
  # put <step>: a call's parts' lines (cc_call's) kept, and the records
  put() { K=$((K + 1)); for p in mode connect-start own-work read lines show sort-open sort-line connect-end; do echo "== $p"; cat "$T/cc-call/$p.out" "$T/cc-call/$p.err" 2>/dev/null || :; done > "$R/$K.$1"; rec "$R/$K.$1.rec"; }
  # direct <step> <command…>: the command run alone inside a call of its own (start, read, the command, the lines, end)
  direct() { _s=$1; shift; K=$((K + 1)); { sh "$CHECKS/connect.sh" start; sh "$CHECKS/round.sh" read; echo "== $_s"; "$@"; echo "rc $?"
      echo '== lines'; sh "$CHECKS/next.sh" triggers --short; sh "$CHECKS/connect.sh" end; } > "$R/$K.$_s" 2>&1 || :; rec "$R/$K.$_s.rec"; }
  cc_call c1 > /dev/null; put nothing-new
  cc_call c2 > /dev/null; put nothing-new-again
  n1=$(cc_tn S02); C=$FAKEGH/issues/$n1; mkdir -p "$C/comments" "$C/cat"; j=$(( $(ls "$C/comments" | grep -c . || true) + 1 ))
  printf 'A note from the team on the order of the list.\n' > "$C/comments/$j"; printf '2026-12-09T09:00:00Z\n' > "$C/cat/$j"; printf '2026-12-09T09:00:00Z\n' > "$C/updated"
  cc_call c3 > /dev/null; put team-comment
  a=$(sed -n 2p "$T/cc-reg" | cut -d' ' -f2); b=$(sed -n 3p "$T/cc-reg" | cut -d' ' -f2); cc_amend "$a" "$b" || exit 1
  cc_call listing > /dev/null; put amend-listed; n=$(cc_tn "$a"); cc_call amend amend "#$n" "Yes, amend #$n" > /dev/null; put amend
  m=$(cc_tn "$b"); cc_drop2 "$m"; set -- $CC_DROP; cc_call listing > /dev/null; put team-drop
  cc_call twomove team-change "#$m" "${1:-ROW-000}" yes 'Yes, move them' -- team-change "#$m" "${2:-ROW-000}" yes 'Yes, move them' > /dev/null; put two-moves
  cc_call ownwork own-work on 'Yes, do your own work' > /dev/null; put own-work; cc_call after-own > /dev/null; put after-own-work
  cc_call engines engines 'claude codex' 'Claude first, Codex beside it' > /dev/null; put engines
  direct ask-decided sh "$CHECKS/round.sh" accept --tickets "$(cc_tn S03)" --outside 'Accepted, the team showed it working'
  direct withdraw sh "$CHECKS/github.sh" tw-hand withdraw "$(cc_tn S04)" --words 'Withdraw it, the step waits'
  direct reopen sh "$CHECKS/github.sh" tw-hand reopen "$(cc_tn S04)" --words 'Reopen it, the step goes on'
  cc_call publish publish S05 'Yes, publish S05' > /dev/null; put publish
  direct step-close sh "$CHECKS/close.sh" step S01
  direct stage-close sh "$CHECKS/close.sh" stage 1
  sed 's/^\(REQ-101 .*\)fail-if:/\1fail-if: (restated)/' PRD.md > "$T/px" && cat "$T/px" > PRD.md; cc_call spec-tree > /dev/null; put spec-tree
  git -c user.email=vid@selftest -c user.name=vid commit -qam 'REQ-101 restated'; cc_call spec-head > /dev/null; put spec-head
  cc_call analysis planning-analysis > /dev/null; put planning-analysis
  git rev-parse HEAD > .vid/tw/applied; cc_call spec-applied > /dev/null; put spec-applied
  cc_call last > /dev/null; put the-last-call )
unset VIDD_OFF VIDM_OFF
( VIDD_OFF=1; VIDM_OFF=1; export VIDD_OFF VIDM_OFF; chain "$TOP/off" ) || fail 'the chain with the parts off failed'
rm -rf "$W"; cp -Rp "$TOP/s0" "$W"
chain "$TOP/on" || fail 'the chain with the parts on failed'
# the court: every step's lines and records equal, step by step
for f in $(cd "$TOP/off" && ls | LC_ALL=C sort -n); do [ -f "$TOP/on/$f" ] || fail "the on side has no $f"
  cmp -s "$TOP/off/$f" "$TOP/on/$f" || { diff "$TOP/off/$f" "$TOP/on/$f" | head -n 20 >&2; fail "step ${f#*.}: the parts on differ from the parts off (above, < off, > on)"; }; done
[ "$(ls "$TOP/off" | grep -c .)" = "$(ls "$TOP/on" | grep -c .)" ] || fail 'the two sides ran a different number of steps'
# the chain did what it names (the moves done on both sides alike)
grep -q '^done amend #' "$TOP/on/"*.amend || fail 'the amendment was not done'
[ "$(grep -c '^done team-change #' "$TOP/on/"*.two-moves)" = 2 ] || fail 'the two team-change moves were not both done'
grep -q '^done own-work on' "$TOP/on/"*.own-work || fail 'the own-work move was not done'
grep -q '^done engines' "$TOP/on/"*.engines || fail 'the engines move was not done'
# the re-plan's moves ran (said here, as each side said them alike): the own proposal made, then applied or shown again
# the re-plan's own proposal made and applied (the form fixture's toy: S02 posted, ROW-012 reworded and committed, so a reset is due):
# the same chain twice from one copy, parts off and on, its lines and records equal
W=$TOP/w2
( T=$W/t; HOME=$W/home; mkdir -p "$T" "$HOME"; export T HOME; PATH="$TOP/clock:$PATH"; export PATH
  . "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
  fm_toy "$W/toy" > "$TOP/gen2.out" 2>&1 && fm_post S02 >> "$TOP/gen2.out" 2>&1 || exit 1
  sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
  g commit -qam 'ROW-012 reworded' ) || { tail -n 20 "$TOP/gen2.out" >&2; fail 'the re-plan toy could not be made'; }
cp -Rp "$W" "$TOP/s2"
chain2() ( R=$1; mkdir -p "$R"; T=$W/t; HOME=$W/home; export T HOME; CLAUDE_CODE_SESSION_ID=parts-court-replan; export CLAUDE_CODE_SESSION_ID
  PATH="$TOP/clock:$T/bin:$PATH"; FAKEGH=$T/gh; export PATH FAKEGH; cd "$W/toy"; printf 'none\n' > "$T/none"; K=0
  rec() { { find .vid "$FAKEGH/issues" "$FAKEGH/prs" -type f 2>/dev/null | LC_ALL=C grep -Ev '\.lock(\.steal)?(/|$)|/objects/|/logs/|/index$' | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$f" "$(cksum < "$f")"; done
      for g in $(find . "$T" -name HEAD -path '*.git/HEAD' 2>/dev/null | LC_ALL=C sort) .git/HEAD; do echo "refs ${g%/HEAD}"; git --git-dir="${g%/HEAD}" for-each-ref --format='%(objectname) %(refname)' 2>/dev/null || :; done; } > "$1"; }
  call() { _s=$1; shift; K=$((K + 1)); { sh "$CHECKS/connect.sh" start; sh "$CHECKS/next.sh" read; echo '== lines'; sh "$CHECKS/next.sh" triggers --short
      echo '== show'; sh "$CHECKS/next-move.sh" call "$@"; echo "rc $?"; sh "$CHECKS/connect.sh" end; } > "$R/$K.$_s" 2>&1 || :; rec "$R/$K.$_s.rec"; }
  call listing; call replan-made implement-replan 'Yes, apply the reset' --review "$T/none"
  call replan-applied implement-replan 'Yes, apply the reset' --review "$T/none"; call after-the-apply )
( VIDD_OFF=1; VIDM_OFF=1; export VIDD_OFF VIDM_OFF; chain2 "$TOP/off2" ) || fail 'the re-plan chain with the parts off failed'
rm -rf "$W"; cp -Rp "$TOP/s2" "$W"
chain2 "$TOP/on2" || fail 'the re-plan chain with the parts on failed'
for f in $(cd "$TOP/off2" && ls | LC_ALL=C sort -n); do [ -f "$TOP/on2/$f" ] || fail "the on side has no $f (the re-plan)"
  cmp -s "$TOP/off2/$f" "$TOP/on2/$f" || { diff "$TOP/off2/$f" "$TOP/on2/$f" | head -n 20 >&2; fail "the re-plan, step ${f#*.}: the parts on differ from the parts off (above, < off, > on)"; }; done
grep -q '^proposal due: ' "$TOP/on2/"*.listing || fail 'the re-plan toy listed no proposal due'
sed -n '/^== show$/,$p' "$TOP/on2/"*.replan-made "$TOP/on2/"*.replan-applied | grep -E '^(done|again|not done|refused|implement-replan) ' | cut -c1-200 > "$TOP/rp"; cat "$TOP/rp"
grep -q 'implement-replan' "$TOP/rp" && ! grep -q 'no proposal is ready' "$TOP/rp" || fail 'the re-plan had no proposal to make or apply, so its scenario shows nothing'
W=$TOP/w
# the on side keeps: a call of its own, the lines made twice, the second reused
( T=$W/t; HOME=$W/home; export T HOME; CLAUDE_CODE_SESSION_ID=call-cost; export CLAUDE_CODE_SESSION_ID; PATH="$TOP/clock:$T/bin:$PATH"; FAKEGH=$T/gh; export PATH FAKEGH; cd "$W/proj"
  sh "$CHECKS/connect.sh" start > "$TOP/k" 2>&1 && sh "$CHECKS/round.sh" read >> "$TOP/k" 2>&1 || exit 1
  sh "$CHECKS/next.sh" triggers > "$TOP/k1" 2>&1; sh "$CHECKS/next.sh" triggers > "$TOP/k2" 2>&1
  cp "$(git rev-parse --absolute-git-dir)/vid-call/plog" "$TOP/plog" 2>/dev/null || :; sh "$CHECKS/connect.sh" end >> "$TOP/k" 2>&1 ) || { cat "$TOP/k" >&2; fail 'the call that checks the keep failed'; }
cmp -s "$TOP/k1" "$TOP/k2" || fail 'the lines made a second time differ'
grep -q '^reused lines' "$TOP/plog" 2>/dev/null || { cat "$TOP/plog" >&2 2>/dev/null || :; fail 'with the parts on, the lines made a second time in a call were not reused (the log above)'; }
echo "call-cost-parts-court: ok ($(ls "$TOP/on" | grep -vc '\.rec$') steps)"
