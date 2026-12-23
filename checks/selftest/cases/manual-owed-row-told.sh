#!/bin/sh
# Purpose: selftest case — GitHub manual: a deploy-owed row no ticket held, its step's tickets closed, reaches the team before its gate (the testing
# strategy, part K). On the writer's toy, stage 1's tickets accepted, ROW-010 (staging-owed, S03) in none of them: the stage's full run is not asked,
# the refusal names the row; the writer owes S03 a follow-up of that row alone and the call's move names it; published, its text holds the row and
# what it is owed; accepted, the stage's run is asked, and the staging ask names the row. A project whose owed rows were in their tickets is owed no
# follow-up and is asked the same run. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "manual-owed-row-told: $*" >&2; tail -n 40 "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; CS=$CHECKS/close.sh; R=owner/code; TAB=$(printf '\t'); W='row ROW-010 is in no ticket yet, not decided'
cs() { RC=0; sh "$CS" "$@" > "$T/out" 2>&1 || RC=$?; }
nis() { ls "$T/gh/issues" | grep -c . || true; }
# tk <n> <kind> <step> <rows,> <header stage>: a ticket published and closed, its rows quoted from the inventory; mg <n>: accepted at a new commit of main
tk() { { printf '# t\n\n## Header\n\n- number: %s\n- kind: %s\n- step: %s\n- stage: %s\n\n## Rows\n\n' "$1" "$2" "$3" "$5"; for r in $(echo "$4" | tr , ' '); do grep "^$r |" INVENTORY.md | sed 's/^/> /'; case $r in SEAM-001) m=seam ;; ROW-010) m=owed-staging ;; *) m=none ;; esac; printf -- '- %s marks: %s\n' "$r" "$m"; done
  printf '\n## Regression rows\n\n'; } > ".vid/tw/out/issue-$1.md"; gh issue create -R $R --title "t$1" --body b --label ticket > /dev/null
  printf 'published %s kind=%s step=%s rows=%s at=%s\n' "$1" "$2" "$3" "$4" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/tw/log; tw_close "$1"; }
mg() { ( cd "$T/dev" && g commit -q --allow-empty -m "m$1" && git push -q origin main ); MC=$(git --git-dir="$T/code.git" rev-parse main)
  P=step-$1-$(printf %.12s "$MC"); echo "$P" >> .vid/decide/merged-prs; printf '%s\t%s\t%s\t%s\n' "$P" "$1" "$MC" "$MC" >> .vid/decide/merges; printf '%s %s %s at=2026-11-19T12:00:00Z\n' "$P" "$1" "$(printf %.12s "$MC")" >> .vid/decide/accepted-at; }
for IN in no yes; do T=$T0/$IN; mkdir "$T"; tw_toy "$T/p"; sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p .vid/round .vid/decide .vid/tw/out
  printf 'close-chunk-minutes: 20\nclose-wait-minutes: 600\n' >> .vid/tw/settings; tw_hand 'engines alpha'; tw_hand 'stage-closed 0 | stand-in: RM at 000000000000 candidate 1'
  printf 'setup-answered key=github-mode value="manual" words="manual, the self-test" at=2026-11-09T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied
  gh issue create -R $R --title t0 --body b > /dev/null; tw_close 1; X=''; [ "$IN" = no ] || X=,ROW-010
  tk 2 skeleton S01 ROW-003,ROW-004 0; mg 2; tk 3 step S02 ROW-001 1; mg 3; tk 4 step S03 "ROW-006,SEAM-001,RULE-001$X" 1; mg 4; tk 5 step S04 ROW-002 1; mg 5
  for r in ROW-003 ROW-004 ROW-001 ROW-006 ROW-002 RULE-001; do tw_hand "row $r accepted"; done; tw_hand 'row SEAM-001 owed'; [ "$IN" = no ] || tw_hand 'row ROW-010 owed'; tw_hand 'closed S01'
  sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row" { print $2 }' | while read -r r; do [ "$r" = ROW-010 ] || grep -q "^row $r " .vid/tw/handed || tw_hand "row $r paid"; done
  sh "$GS" tw-sync > "$T/out" 2>&1 || fail 'tw-sync failed'; sh "$GS" results-fetch > /dev/null 2>&1 || fail 'results-fetch failed'
  if [ "$IN" = no ]; then n0=$(nis); cs stage 1; [ "$RC" = 1 ] && [ "$(nis)" = "$n0" ] && grep -q "^refused stage 1: .*$W" "$T/out" || fail "the stage's run was asked, or the row is not named"
    sh "$CHECKS/writer.sh" due --why > "$T/out" 2>&1 || fail 'due failed'; grep -qx 'new step S03' "$T/out" && grep -qx 'followup S03 ROW-010' "$T/out" || fail 'the writer owes S03 no follow-up of the row alone'
    sh "$CHECKS/round.sh" read > /dev/null 2>&1 || :; sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'triggers failed'
    grep "^move${TAB}publish${TAB}S03" "$T/out" | grep -qF 'and its tests in no ticket yet, ROW-010,' || fail 'the move does not name the row'
    sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'; TW_WORDS='Yes, publish it'; tw_post step S03 || { cat "$T/werr" "$T/post" >> "$T/out" 2>/dev/null; fail 'the follow-up was not published'; }
    B=".vid/tw/out/issue-$TW_N.md"; cp "$B" "$T/out"; grep -q '^> ROW-010 | ' "$B" && grep -q '^- ROW-010 marks: .*owed-staging' "$B" && ! grep -q '^> ROW-006 ' "$B" || fail 'the follow-up does not hold the row alone, with what it is owed'
    cs stage 1; ! grep -q "$W" "$T/out" || fail 'the stage still says the row is in no ticket'
    tw_close "$TW_N"; mg "$TW_N"; tw_hand 'row ROW-010 owed'; sh "$GS" tw-sync > /dev/null 2>&1; sh "$GS" results-fetch > /dev/null 2>&1
  else sh "$CHECKS/writer.sh" due > "$T/out" 2>&1 || fail 'due failed'; ! grep -q . "$T/out" || fail 'a project whose owed rows are in their tickets is owed a ticket'; fi
  cs stage 1; [ "$RC" = 0 ] && grep -q '^asked [0-9]* close stage-1$' "$T/out" || fail "the stage's run was not asked"
  K=.vid/decide/stage/1/1; mkdir -p "$K/d1"; : > "$K/passed"; : > "$K/done"; : > "$K/d1/passed"; printf 'staging\thttp://127.0.0.1:5001\n' > "$K/d1/read"
  cs ask --cs 1; I=$(ls "$T/gh/issues" | sort -n | tail -n 1); cat "$T/gh/issues/$I/body" >> "$T/out"; [ "$RC" = 0 ] && grep -q '^- chunk p1c.*ROW-010' "$T/out" || fail 'the staging ask does not name the row'
done
echo 'manual-owed-row-told: ok'
