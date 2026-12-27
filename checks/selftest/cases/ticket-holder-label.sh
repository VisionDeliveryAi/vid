#!/bin/sh
# Purpose: selftest case — a new ticket carries its holder's label as its publish returns, and not before its text is whole (docs/specs/FLOW-WAITS-SPEC.md,
# B'; checks/github.sh tw-post), on TW's toy and the fake gh, github.sh called with no round: lanes web and api, DevAgents a (web), b (api), s (the stage
# holder) and c (none). While routing: a step's ticket, a fix, a reached ticket and a task, each its holder's, one `holder` line, no holder's label on the issue at any
# earlier write; the project's own form (issue-form:) the same. A part that fails leaves an issue with no holder's label and no `published` line, which DevAgent b's next
# does not claim. A label that fails leaves the ticket published, said, with no `holder` line, and the next round step puts it on. The round step after changes no label.
# None before routing, with no registry, for a lane nobody holds, and in GitHub manual. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "ticket-holder-label: $*" >&2; cat "$T/out" "$T/post" "$T/werr" >&2 2>/dev/null; exit 1; }
DM=''; [ ! -d "$CHECKS/../devagent" ] || DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
tw_toy "$T/toy"; mkdir -p forms; fm_form forms/issue.md; g add forms/issue.md; g commit -qm 'the issue form'; GS=$CHECKS/github.sh; R=owner/code
# a gh before the fake's: at every write to an issue, its holder's labels then, in $T/seen; $T/nopart fails a part of the text, $T/nolabel a holder's label
mkdir -p "$T/b0"; cat > "$T/b0/gh" <<EOF
#!/bin/sh
case "\$1 \$2" in 'issue comment'|'issue edit') case " \$* " in *' --add-label dev-'*) [ ! -f "$T/nolabel" ] || { echo 'gh: no label' >&2; exit 1; } ;; esac
  echo "\$2 \$3 \$(grep '^dev-' "$T/gh/issues/\$3/labels" 2>/dev/null | paste -sd , -)" >> "$T/seen"
  case " \$* " in *' --body-file '*) [ ! -f "$T/nopart" ] || { echo 'gh: no part' >&2; exit 1; } ;; esac ;; esac
exec "$(command -v gh)" "\$@"
EOF
chmod +x "$T/b0/gh"; PATH=$T/b0:$PATH; export PATH; : > "$T/seen"
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }
labs() { grep -x 'dev-.*' "$T/gh/issues/$1/labels" 2>/dev/null | paste -sd ' ' - || true; }
is() { [ "$(labs "$1")" = "${2:+dev-$2}" ] || fail "#$1 carries '$(labs "$1")', not '${2:+dev-$2}' ($3)"; [ "$(sed -n "s/^holder $1 \([^ ]*\) at=.*/\1/p" .vid/decide/holders 2>/dev/null | paste -sd ' ' -)" = "$2" ] || fail "#$1's holder lines are not '$2' ($3)"; }
late() { ! grep -qE "^(comment|edit) $1 dev-" "$T/seen" || { cp "$T/seen" "$T/out"; fail "#$1 carried its holder's label before its last write ($2)"; }; grep -q "^edit $1 " "$T/seen" || grep -q "^comment $1 " "$T/seen" || fail "the fixture saw no write to #$1"; }
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
keep() { mkdir -p "$T/k/$1"; for d in toy gh; do cp -R "$T/$d" "$T/k/$1/"; done; }
back() { cd "$T"; for d in toy gh; do rm -rf "${T:?}/$d"; cp -R "$T/k/$1/$d" "$T/$d"; done; cd "$T/toy"; : > "$T/seen"; }
post() { tw_post "$@" || fail "the ticket '$*' was not posted"; }
pt_teams 'web | the pages | strict | 1' 'api | the service | core | 1'
pt_rs 's/^\(step S0[124] .*lane:\) devagent/\1 web/'; pt_rs 's/^\(step S0[35] .*lane:\) devagent/\1 api/'
sh "$CHECKS/plan.sh" change other 'the lanes by team' --trigger scope-change --evidence step:S02 --expect 'two lanes' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; tw_skel || fail 'the skeleton round failed'; M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges
tw_start S02 || fail 'S02 did not start'; tw_start S03 || fail 'S03 did not start'; keep none
# no registry
post step S03; is "$TW_N" '' 'no registry'
back none; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
printf 'devagent: a | lanes: web | engineer: eng-a\ndevagent: b | lanes: api | engineer: eng-b\ndevagent: s | lanes: - | stage | engineer: eng-s\ndevagent: c | lanes: - | engineer: eng-c\n' >> .vid/tw/settings
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'; keep unrouted; post step S03; is "$TW_N" '' 'before routing'
back unrouted; for x in s a b c; do say "$RN" "vid: devagent $x | engineer: eng-$x"; done; rd step; grep -q '^routing stage=s ' .vid/tw/log || fail 'routing did not begin'; keep routed
# each kind, as its publish returns, and after a round step
post step S02; is "$TW_N" a "S02's ticket"; post step S03; S=$TW_N; is "$S" b "a step's ticket"; late "$S" "a step's ticket"
tw_hand 'row ROW-003 failing'; tw_hand 'fix ROW-003 | ROW-003: x in chromium | close #90 of S01: none'; post fix ROW-003; F=$TW_N; is "$F" a 'a fix'; late "$F" 'a fix'
tw_hand 'reached ROW-004 REQ-001'; post reached; Q=$TW_N; is "$Q" a 'a reached ticket'; late "$Q" 'a reached ticket'
mkdir -p .vid/tw/tasks; printf 'task: Make the deploy finish\nserves: none\nwhy:\n> the deploy said: it stopped at its second step\ndone when:\n- A deploy finishes.\n' > .vid/tw/tasks/t1.md
sh "$GS" tw-hand task t1 --to c > "$T/out" 2>&1 || fail 'the task was not published'; K=$(sed -n 's/^published \([0-9]*\) kind=task key=t1 .*/\1/p' .vid/tw/log); is "$K" c 'a task'; late "$K" 'a task'
rd step; for x in "$S b" "$F a" "$Q a" "$K c"; do is ${x% *} ${x#* } 'after a round step'; done
# a part that fails: no holder's label, not on record, and not claimed by b
back routed; : > "$T/nopart"; L=$(ls "$T/gh/issues" | sort -n | tail -n 1); ! tw_post step S03 || fail 'the publish did not fail'; H=$(ls "$T/gh/issues" | sort -n | tail -n 1); [ "$H" -gt "$L" ] || fail 'the fixture: no issue was made'
[ -z "$(labs "$H")" ] && ! grep -q "^published $H " .vid/tw/log || fail "half written, #$H carries '$(labs "$H")', or is on record"; rm -f "$T/nopart"
claims() { RC=0; (cd "$T/wb" && DM_WORK=$T/wb sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "b's next failed ($RC)"; }
if [ -n "$DM" ]; then mkdir -p "$T/wb"; (cd "$T/wb" && sh "$DM" here $R b) > "$T/out" 2>&1 || fail 'dm.sh here failed'; claims; ! grep -q "^claim $H\$" "$T/out" || fail "b claims the half written #$H"; gh issue edit "$H" -R $R --add-label dev-b > /dev/null; claims; grep -q " $H\$" "$T/out" || fail "the fixture: b's next does not see #$H by its label"; fi
# a label that fails: published, said, and put on by the next round step
back routed; : > "$T/nolabel"; post step S03; grep -q "ticket #$TW_N is posted, but its label dev-b could not be put on" "$T/post" || fail 'the label that failed is not said'; is "$TW_N" '' 'the label failed'; rm -f "$T/nolabel"; rd step; is "$TW_N" b 'put on by the round step'
# a lane nobody holds
back routed; sed 's/^devagent: b | lanes: api /devagent: b | lanes: - /' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings; post step S03; is "$TW_N" '' 'a lane with no holder'
# the project's own form; then GitHub manual, in it
back routed; printf 'issue-form: forms/issue.md\n' >> .vid/tw/settings; keep form
post step S03; grep -q "^published $TW_N .* form=" .vid/tw/log || fail 'not in the form'; is "$TW_N" b 'in the form'; late "$TW_N" 'in the form'
back form; printf 'setup-answered key=github-mode value="manual" words="manual, the self-test" at=2026-11-09T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; sh "$GS" spec-export > "$T/out" 2>&1 || fail 'no export in GitHub manual'; TW_WORDS='Yes, publish S03'; post step S03; is "$TW_N" '' 'GitHub manual'
echo 'ticket-holder-label: ok'
