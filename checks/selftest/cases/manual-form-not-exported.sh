#!/bin/sh
# Purpose: selftest case — the issue form is no part of the export (checks/github.sh exptree), so a change to the form alone holds no
# ticket. On the form fixture's toy (fixtures/form.sh), GitHub manual, `layout: one` and `spec-path:` set: the export E1 holds no
# form path; E1 published, S01 posted; a commit changing only the form; `tw-hand publish S02` posts S02 in the new form and logs no
# `export` line naming a new export (the export changes nothing). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "manual-form-not-exported: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh
fm_toy "$T/toy" || fail 'the toy could not be made'
grep -v '^layout:\|^spec-repo:' .vid/tw/settings > "$T/s"; printf 'layout: one\nspec-path: upstream/vid\n' >> "$T/s"; cat "$T/s" > .vid/tw/settings
HOME=$T/home; export HOME; mkdir -p "$HOME"
x() { sh "$GS" "$@" > "$T/out" 2>&1 || fail "github.sh $1 failed"; }
ex() { awk '$1 == "export" { v = $2 } END { print v }' .vid/tw/log; }
x spec-export; E1=$(ex)
x spec-publish --words 'Yes, publish the spec'
fm_post S01 || { cp "$T/post" "$T/out"; fail 'S01 was not posted'; }
# the form alone changed, committed at HEAD; the applied version is unchanged
printf '\nThe toy team reads every ticket on Mondays.\n' >> forms/issue.md; g commit -qam 'the issue form, one more line'
E0=$(ex); stg() { printf 'stage name=replan state=%s session=hand%s at=%s\n' "$1" "$2" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events; }
stg start ' records=29'; RC=0; sh "$GS" tw-hand publish S02 --words 'Yes, publish S02' > "$T/out" 2>&1 || RC=$?; stg end ''
[ "$RC" = 0 ] || fail "tw-hand publish S02 exited $RC after a change to the form alone"
N=$(awk '$1 == "published" && / step=S02 / { print $2 }' .vid/tw/log | tail -n 1); [ -n "$N" ] || fail 'S02 was not posted'
grep -q 'The toy team reads every ticket on Mondays' "$FAKEGH/issues/$N/body" || { cp "$FAKEGH/issues/$N/body" "$T/out"; fail 'S02 is not in the form committed at HEAD'; }
[ "$E0" = "$E1" ] && [ "$(ex)" = "$E1" ] || fail "a change to the form alone made a new export: $(grep '^export ' .vid/tw/log | tail -n 1)"
! git --git-dir=.vid/spec.git ls-tree -r --name-only "$(ex)" | grep -qx 'forms/issue.md' || fail 'the export holds the issue form'
exit 0
