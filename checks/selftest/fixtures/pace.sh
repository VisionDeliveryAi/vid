# Purpose: selftest fixture — projects whose days are known by their making (docs/specs/PACE-TAB-SPEC.md §11), for pace-history. Sourced after
# tw-toy.sh, results-reports.sh and closes.sh. The scripts read one clock, the file $PC_CLOCK: pc_shim puts a `date` before the system's that
# reads it and goes one second on at each read; `on <day> [<time>]` sets it. `pc_toy <auto|manual>` makes the writer's toy (33 tests, S01 in stage
# 0, S02 to S04 in stage 1, S05 in stage 2) on 2 November 2026, in that GitHub mode, in $T/toy. The records are then the scripts' own:
#   pub <n> <step> <row>…     ticket n, published now; a row as ROW-002, or ROW-002:2 for a journey of two transitions; its other marks by MK
#   dec <n> <row=state>…      a decision on ticket n at a new head (or HEAD=<commit>), by decide.sh from an evidence file holding those rows: pass,
#                             fail, miss (no fault folder), owed, reg (a test run again, passing), regf (the same, failing). GitHub auto: on pull request n + 20
#   own <n> <row=state>…      the same at the head of the ticket's own pull request, its ask the one that stands (GitHub manual's pr-asks, the newest
#                             alone); its merge, by mrg, is then another commit, and its ask goes
#   mrg <n>                   ticket n's newest decision on the record by decide.sh merged, its merge line as round.sh writes it
#   word <row> <word>         the handed record's word of a row is that one, else the case fails: what each scene says happened did
#   plan <what> <why> <sed>…  the plan block changed by sed and recorded by plan.sh change
#   landed <row>…             a landing's records of those rows, by land.sh's own function
#   pace [<file>]             the program's line, as next-page.sh makes it
# The case defines fail. Env: CHECKS, T.
pc_shim() { if [ -n "${PC_CLOCK:-}" ]; then on 2026-11-02 08:00:00; return 0; fi; _rd=$(command -v date); mkdir -p "$T/bin"; PC_CLOCK=$T/clock; export PC_CLOCK; echo 2026-11-02T08:00:00Z > "$PC_CLOCK"
  { printf '#!/bin/sh\nD=%s\n' "'$_rd'"; cat <<'D'
for a; do case $a in -j|-r*|-d*|-v*|-f) exec "$D" "$@" ;; esac; done
t=$(cat "$PC_CLOCK"); f=''; for a; do case $a in +*) f=$a ;; esac; done; F='%Y-%m-%dT%H:%M:%SZ'
if s=$("$D" -u -j -f "$F" "$t" +%s 2>/dev/null); then "$D" -u -r $((s + 1)) "+$F" > "$PC_CLOCK"; exec "$D" -u -r "$s" "${f:-+%c}"
else s=$("$D" -u -d "$t" +%s); "$D" -u -d "@$((s + 1))" "+$F" > "$PC_CLOCK"; exec "$D" -u -d "@$s" "${f:-+%c}"; fi
D
  } > "$T/bin/date"; chmod +x "$T/bin/date"; PATH=$T/bin:$PATH; export PATH; }
on() { echo "$1T${2:-09:00:00}Z" > "$PC_CLOCK"; }
pc_toy() { PCM=$1; tw_toy "$T/toy" || return 1; mkdir -p .vid/results .vid/decide .vid/round .vid/tw/out "$T/r"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || return 1
  printf 'close-chunk-minutes: 20\nclose-wait-minutes: 600\n' >> .vid/tw/settings; git rev-parse HEAD > .vid/tw/applied; : > .vid/round/read; PCN=0
  gh issue create -R owner/code --title t1 --body b > /dev/null
  printf 'setup-answered key=github-mode value="%s" words="the self-test" at=2026-11-02T08:00:00Z\n' "$PCM" >> .vid/plan/setup; tw_hand 'engines alpha'; }
pub() { n=$1; s=$2; shift 2; k=step; [ "$s" != S01 ] || k=skeleton; [ -z "${FOL:-}" ] || k=fix; ids=$(echo "$*" | sed 's/:[0-9]*//g; s/ /,/g')
  { printf '# t\n\n## Header\n\n- number: %s\n- kind: %s\n- rows: %s\n- follows: %s\n\n## Rows\n\n' "$n" "$k" "$(echo "$ids" | tr , ' ')" "${FOL:-0}"
    for r; do case $r in *:*) printf '> %s | journey | j | b | n/a | x. transitions: 1. a at b · 2. f at g | REQ-001 | o\n- %s marks: journey\n' "${r%:*}" "${r%:*}" ;;
      *) printf '> %s | behavior | a | b | n/a | x | REQ-001 | o\n- %s marks: %s\n' "$r" "$r" "${MK:-none}" ;; esac; done; printf '\n## Regression rows\n\nnone\n'; } > ".vid/tw/out/issue-$n.md"
  gh issue create -R owner/code --title "t$n" --body b --label ticket > "$T/pub"; grep -q "/$n\$" "$T/pub" || fail "the next ticket is not $n: $(cat "$T/pub")"; mkdir -p "$T/gh/prs/$((n + 20))/comments"; printf 'ticket: #%s\n\nDecisions: none\n' "$n" > "$T/gh/prs/$((n + 20))/body"; : > "$T/gh/prs/$((n + 20))/labels"
  printf 'published %s kind=%s step=%s rows=%s at=%s\n' "$n" "$k" "$s" "$ids" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/tw/log; }
pc_head() { PCN=$((PCN + 1)); ( cd "$T/dev" && git -c user.name=a -c user.email=a@b commit -q --allow-empty -m "h$PCN" && git push -q origin main ); git -C "$T/dev" rev-parse HEAD; }
dec() { n=$1; shift; H=${HEAD:-$(pc_head)}; h=$(printf %.12s "$H"); if [ "$PCM" = auto ]; then k=pr-$((n + 20)); l="pull request $((n + 20)), head $H"; set -- --pr $((n + 20)) --head "$H" -- "$@"; else k=step-$n; l="at $H"; set -- --at "$H" -- "$@"; fi; a=''
  while [ "$1" != -- ]; do a="$a $1"; shift; done; shift
  { printf 'ticket %s, %s\nreport head %s-%s-1 read: alpha\n' "$n" "$l" "$k" "$h"; for r; do case ${r#*=} in pass) x='behavior	red	passed	n/a	' ;; fail) x='behavior	red	failed	n/a	it broke' ;;
    miss) x='behavior	red	passed	missing	no fault folder' ;; owed) x='difference	n/a	owed	n/a	' ;; reg) x='regression	n/a	passed	n/a	' ;; regf) x='regression	n/a	failed	n/a	it broke' ;; esac; printf '%s\t%s\n' "${r%%=*}" "$x"; done; echo 'environments: 2'; } > ".vid/results/$k-$h.txt"
  sh "$CHECKS/decide.sh" decide --ticket "$n" $a > "$T/out" 2>&1 || fail "the decision on ticket $n failed"; }
mrg() { n=$1; if [ "$PCM" = auto ]; then k=$((n + 20)); H=$(cat ".vid/decide/last-pr-$k"); set -- --pr "$k"; else H=$(cat ".vid/decide/last-step-$n"); k=step-$n-$(printf %.12s "$H"); set -- --ticket "$n"; fi
  sh "$CHECKS/decide.sh" merged "$@" > "$T/out" 2>&1 || fail "ticket $n's merge was not recorded"; echo "$k" >> .vid/decide/merged-prs; M=$H
  if awk -F'\t' -v n="$n" '$2 == n { f = 1 } END { exit !f }' .vid/decide/pr-asks 2>/dev/null; then M=$(pc_head); ask "$n" ''; fi; printf '%s\t%s\t%s\t%s\n' "$k" "$n" "$H" "$M" >> .vid/decide/merges; tw_close "$n"; }
ask() { touch .vid/decide/pr-asks; awk -F'\t' -v n="$1" '$2 != n' .vid/decide/pr-asks > "$T/pa"; [ -z "$2" ] || printf '%s\t%s\t%s\n' "$(($1 + 20))" "$1" "$2" >> "$T/pa"; cat "$T/pa" > .vid/decide/pr-asks; }
own() { HEAD=$(pc_head); ask "$1" "$HEAD"; dec "$@"; HEAD=''; }
word() { w=$(sed -n "s/^row $1 \([^ |]*\).*/\1/p" .vid/tw/handed | tail -n 1); [ "$w" = "$2" ] || fail "on $(cat "$PC_CLOCK") the record says of $1: '$w', not '$2'"; }
plan() { _w=$1; _y=$2; shift 2; for _e; do sed "$_e" .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md; done
  sh "$CHECKS/plan.sh" change "$_w" "$_y" --trigger unknown --expect 'the steps build in order' > "$T/out" 2>&1 || fail "the plan change was refused: $_y"; }
landed() { rm -rf "$T/draft"; mkdir -p "$T/draft"; for r; do printf 'reset\t%s\trow\n' "$r"; done > "$T/draft/sets"; echo 'the self-test' > "$T/draft/why"; git rev-parse HEAD > "$T/draft/base"
  { sed -e '/^CMD=/,$d' -e 's#^HERE=.*#HERE=$CHECKS#' "$CHECKS/land.sh"; echo 'records . 0123456789ab "$1"'; } > "$T/land.sh"; sh "$T/land.sh" "$T/draft" > "$T/out" 2>&1 || fail "the landing of $* was not recorded"; }
pace() { sh "$CHECKS/planner.sh" steps > "$T/pst" 2>/dev/null || : > "$T/pst"
  PACE_LOG=.vid/tw/log PACE_EV=.vid/metrics-events PACE_ST="$T/pst" awk "$(sed -n "/^RNG=/,/return r }'/p" "$CHECKS/lib.sh" | sed "1s/^RNG='//; \$s/'\$//")
$(cat "$CHECKS/lib/pace.awk")" < /dev/null; }

# ---- the field in the panel's files (PACE-TAB part B), for vid-console and list-board ----
# pf_field <auto|manual> <the file> <the scripts' folder> <row>: next-page.sh's `pace` in that file and its kept line, .vid/face/pace.cache, on a toy
# with a ticket 2 published and no decision on the row: kept while nothing it reads changed (a mark put in the kept line stands, so the program was not
# run), worked out again when any of it did, `old` while the plan cannot be read, none when the program fails. The case defines, beside fail: pf_w, one
# write, its exit in PF_RC; pf_off and pf_on, the plan made unreadable and readable again. The scripts' folder is the case's own copy; what it adds
# to the records stays
pf_field() { PF_J=$2; _c=${3:?}; _r=$4; _K=.vid/face/pace.cache; _h=aaaabbbbcccc; _H=${_h}dddd; _k=0
  [ ! -L "$_c/lib" ] || { mv "$_c/lib" "$T/lib.link"; cp -R "$CHECKS/lib" "$_c/lib"; }
  # the toy's plan was recorded by the real clock: before its first ticket here
  sed '/^plan-change /s/ at=[^ ]*$/ at=2026-11-02T08:00:00Z/' .vid/metrics-events > "$T/pf1" && cat "$T/pf1" > .vid/metrics-events
  pf_w; [ "$PF_RC" = 0 ] || fail "a write failed ($PF_RC)"; pf_is "$(pf_kept)" 'the first write'
  # a decision on the record: the row is done on its day
  mkdir -p .vid/decide; if [ "$1" = auto ]; then printf '2026-12-07T09:00:00Z\t22\t%s\t%s\taccepted\n' "$_h" "$_r" >> .vid/decide/log; printf '22\t2\t%s\t%s\n' "$_H" "$_H" >> .vid/decide/merges
  else printf '2026-12-04T09:00:00Z\tstep-2\t%s\t%s\taccepted\n' "$_h" "$_r" >> .vid/decide/log; printf 'step-2-%s\t2\t%s\t%s\n' "$_h" "$_H" "$_H" >> .vid/decide/merges; printf 'step-2 2 %s at=2026-12-07T09:00:00Z\n' "$_h" >> .vid/decide/accepted-at; fi
  echo "row $_r accepted | stand-in: the self-test" >> .vid/tw/handed; a=$(pf_kept); pf_w; pf_is "$(pf_kept)" 'a decision'; [ "$(pf_kept)" != "$a" ] || fail 'a decision did not change the history'
  _n=$(pf_done); pf_kept | grep -q "\\[\"2026-12-07\",$_n,[0-9]*,1,0,0,0,0\\]\\],\"releases\"" || fail "the decision is not the last day of the history, with the record's $_n tests done: $(pf_kept)"
  # nothing it reads changed: the kept line is read, not made, though another event and another line of the log came
  pf_mark; cp "$_K" "$T/pf0"; echo 'ticket-state n=2 at=2026-12-08T09:00:00Z' >> .vid/metrics-events; echo 'withdrawn 99 decision=owner at=2026-12-08T09:00:00Z' >> .vid/tw/log
  pf_w; pf_w; cmp -s "$_K" "$T/pf0" || fail 'with nothing it reads changed, the line was made again'; pf_is "$(pf_kept)" 'a write with nothing changed'
  # each record it reads, one after another
  for f in .vid/tw/handed .vid/tw/to-place .vid/decide/log .vid/decide/rulings .vid/decide/merges .vid/decide/accepted-at .vid/decide/pr-asks "$_c/lib/pace.awk"; do pf_mark; echo '#' >> "$f"; pf_new "a change of ${f##*/}"; done
  pf_mark; echo 'published 98 kind=step step=S03 rows=- at=2026-12-08T09:00:00Z' >> .vid/tw/log; pf_new 'a published ticket'
  for e in plan-change stage-paid accepted-outside close-failing; do pf_mark; echo "$e -" >> .vid/metrics-events; pf_new "a $e event"; done
  pf_mark; : > .vid/plans/000000000000.plan; pf_new 'a plan kept'
  pf_mark; sed 's/^\(step S03 | name: [^|]*[^| ]\) *|/\1, again |/' .vid/RUN-STATE.md > "$T/pf1" && ! cmp -s "$T/pf1" .vid/RUN-STATE.md && cat "$T/pf1" > .vid/RUN-STATE.md || fail 'the step could not be renamed'; pf_new "the plan's steps"
  # a kept line cut off, in its middle and before its end, is made again
  cp "$_K" "$T/pf0"; b=$(pf_kept); { sed -n 1p "$T/pf0"; printf '%.40s' "$b"; } > "$_K"; pf_w; cmp -s "$_K" "$T/pf0" || fail 'a kept line cut off was not made again'; sed '$d' "$T/pf0" > "$_K"; pf_w; cmp -s "$_K" "$T/pf0" || fail 'a kept line with no end was not made again'; pf_is "$b" 'a kept line made again'
  # a close finds the test red, and the plan cannot be read: the last line, saying it is old; the plan readable again, the day is there
  echo "close-failing step=S02 row=$_r issue=9 at=2026-12-09T09:00:00Z" >> .vid/metrics-events; echo "row $_r failing | stand-in: the self-test" >> .vid/tw/handed
  pf_off; pf_w; pf_is "\"pace\":{\"old\":1,${b#*\{}" 'the plan unreadable'; cmp -s "$_K" "$T/pf0" || fail 'the kept line changed while the plan could not be read'
  pf_on; pf_w; [ "$PF_RC" = 0 ] || fail 'the plan is readable again, and the write failed'; pf_is "$(pf_kept)" 'the plan readable again'; ! grep -q '"old":1' "$PF_J" || fail 'old, with the plan readable'
  pf_kept | grep -q "\\[\"2026-12-09\",$(pf_done),[0-9]*,0,0,0,0,1\\]\\],\"releases\"" && [ "$(pf_done)" = $((_n - 1)) ] || fail "the close's day is not the last of the history: $(pf_kept)"
  # the program failing: the file whole, without it; the program back, it is there again
  cp "$_c/lib/pace.awk" "$T/pf1"; echo '}' >> "$_c/lib/pace.awk"; b=$(pf_kept); pf_w; [ "$PF_RC" = 0 ] && ! grep -q '"pace"' "$PF_J" || fail "the program failing did not leave the file without the field ($PF_RC)"
  if command -v jq > /dev/null 2>&1; then jq -e .format "$PF_J" > /dev/null; else python3 -c 'import json, sys; json.load(open(sys.argv[1]))' "$PF_J"; fi || fail 'the program failing left a file not whole'
  cp "$T/pf1" "$_c/lib/pace.awk"; pf_w; pf_is "$b" 'the program back'; }
pf_kept() { sed -n 2p "$_K" 2>/dev/null; }
pf_is() { case $1 in '"pace":{'*) ;; *) fail "$2: no line is kept" ;; esac; grep -qF -- "$1," "$PF_J" || fail "$2: the field is not the line kept: $(grep -o '"pace":.\{0,200\}' "$PF_J" || echo none)"; }
pf_mark() { _k=$((_k + 1)); sed "s/\"noDay\":[0-9]*/\"noDay\":77700$_k/" "$_K" > "$T/pf2" && cat "$T/pf2" > "$_K"; }
pf_new() { pf_w; [ "$PF_RC" = 0 ] || fail "the write after $1 failed ($PF_RC)"; ! grep -q '"noDay":777' "$_K" "$PF_J" || fail "$1 did not have the history worked out again"; pf_is "$(pf_kept)" "$1"; }
# pf_done: the plan's tests the handed record has as accepted, as the Project tab counts them
pf_done() { sh "$CHECKS/planner.sh" steps | cut -f4 | tr ' ' '\n' | awk 'FILENAME == ARGV[1] { if ($1 == "row") S[$2] = $3; next } S[$1] ~ /^(accepted|accepted-by-ruling|paid|known-limit)$/ { n++ } END { print n + 0 }' .vid/tw/handed -; }
