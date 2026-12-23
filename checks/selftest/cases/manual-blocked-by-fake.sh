#!/bin/sh
# Purpose: selftest case — a ticket is never blocked by a step that fakes its own, nor by one that builds on such a step (SP-F87). On the
# form fixture's toy, S02 works against a fake of S04, and S04 builds on S02 and S03: S04 posted is blocked by S03's ticket alone, in its
# body and its links, and S02 posted later links nothing to it. With S03 building on S02, S04's body names none, and S03 posted later links
# nothing. The plan page notes both, the check stays clean. A ticket posted before that names such a ticket (its body as the team edits it,
# under the form's heading, or under a heading of Blocked by) is one `warning blocked-by` line of the triggers naming it, gone once the body
# names it no more; with no step faking another, none. Env: CHECKS.
# selftest-reads: its fixture alone — GitHub manual's toy, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
TT=$(mktemp -d); trap 'rm -rf "$TT"' EXIT; T=$TT/a; mkdir "$T"
export HOME="$TT/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "manual-blocked-by-fake: $*" >&2; tail -n 8 "$T/post" "$T/out" >&2 2>/dev/null; exit 1; }
bl() { cat "$FAKEGH/issues/$1/blocked-by" 2>/dev/null | paste -sd , -; }
dep() { sed -n '/^## Depends on$/,/^## Works/p' "$FAKEGH/issues/$1/body" | sed '1d;$d' | grep -v '^$' | paste -sd '|' -; }
plan() { sh "$CHECKS/plan.sh" change other "$1" --trigger initial --expect 'the same steps' > "$T/out" 2>&1 && tw_ratify 'Yes, so' || fail "$1: not recorded"; }
warned() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "the read failed"; sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'the triggers failed'; grep '^warning	blocked-by	' "$T/out" || :; }
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S03 || fail 'S03 was not posted'; N3=$FM_N
[ -z "$(warned)" ] || fail 'a warning with no step built on one that fakes it'
pt_rs 's/^\(step S02 .*\)$/\1 | fakes: S04/'; plan 'S02 works against a fake of S04'
sh "$CHECKS/planner.sh" page > "$T/out" 2>&1 || fail 'the page failed'
grep -qxF -- '- S04 builds on S02, directly or through others, which fakes: S04: each waits on the other once the fake gives way to the real step; its ticket is blocked by no such step' .vid/plan/PLAN-PAGE.md || fail 'the page does not note the step'
sh "$CHECKS/planner.sh" check > "$T/out" 2>&1 || fail 'the note refuses the plan'
fm_post S04 || fail 'S04 was not posted'; N4=$FM_N
[ "$(bl "$N4")" = "$N3" ] && [ "$(dep "$N4")" = "#$N3|none" ] || fail "S04 is blocked by '$(bl "$N4")', its body says '$(dep "$N4")'"
fm_post S02 || fail 'S02 was not posted'; N2=$FM_N; [ "$(bl "$N4")" = "$N3" ] || fail "S02 posted later blocks S04, which it fakes: $(bl "$N4")"
[ -z "$(warned)" ] || fail 'a warning for a ticket posted right'
# posted before ViD left it out: the body names S02's ticket
W="warning	blocked-by	#$N4	fake	names #$N2, the tickets of steps that work against a fake of S04 or build on one that does"
fm_team_edit "$N4" "s/^#$N3\$/#$N3, #$N2/"; case $(warned) in "$W"*) ;; *) fail 'the ticket naming the faking step is not said' ;; esac
sh "$CHECKS/next.sh" triggers --short > "$T/out" 2>&1; grep -q "^warning	blocked-by	fake	1	#$N4: names #$N2" "$T/out" || fail 'the short form does not name it'
fm_team_edit "$N4" "s/^#$N3, #$N2\$/#$N3/; s/^## Depends on\$/## Needs/; s/^The toy team.s own checklist line\.\$/## Blocked by\\
\\
#$N2\\
\\
## Else\\
\\
see #$N2/"; case $(warned) in "$W"*) ;; *) fail 'a heading of the team that says Blocked by is not read' ;; esac
fm_team_edit "$N4" "/^## Blocked by\$/,/^## Else\$/d"; [ -z "$(warned)" ] || fail 'a ticket named elsewhere in the body is taken for a blocker'
# at depth: S03 builds on S02, so neither blocks S04
T=$TT/b; mkdir "$T"; fm_toy "$T/toy" || fail 'the second toy could not be made'
pt_rs 's/^\(step S02 .*\)$/\1 | fakes: S04/'; pt_rs 's/^\(step S03 .*builds-on: \)S01/\1S02/'; plan 'S03 builds on S02'
fm_post S02 || fail 'S02 was not posted'; N2=$FM_N; fm_post S04 || fail 'S04 was not posted'; N4=$FM_N
[ -z "$(bl "$N4")" ] && [ "$(dep "$N4")" = 'none|none' ] || fail "at depth S04 is blocked by '$(bl "$N4")', its body says '$(dep "$N4")'"
fm_post S03 || fail 'S03 was not posted'; [ "$(bl "$FM_N")" = "$N2" ] || fail "S03 is not blocked by S02's ticket"; [ -z "$(bl "$N4")" ] || fail 'S03 posted later blocks S04'
echo 'manual-blocked-by-fake: ok'
