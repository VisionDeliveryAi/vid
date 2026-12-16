#!/bin/sh
# Purpose: selftest case — the team's rules changed since ViD read them is said with the move, before the owner's yes (SP-F70). On the
# form fixture's toy (fixtures/form.sh) in GitHub manual with `layout: one` and the team's rules on record (fixtures/post-rules.sh), its
# source a file the code repository's main does not hold as the record read it: a reworded row committed and the call's read made,
# `replan.sh ready` prints `needs settings missing apply owner …` naming the file and `/vid:vid-mode manual`, and the implement-replan
# move of `next.sh triggers` carries both among what its posts lack; `warning rules` is said as before. It refuses nothing: ready and
# `replan.sh scope` exit 0. A read that finds the rules as recorded takes it away, the same call's kept parts not hiding either. With a
# separate spec repository too (the tickets are posts as well). GitHub auto has no such move and no record of the team's rules. Env: CHECKS.
# selftest-limit: 1200 s
# selftest-reads: its fixtures alone — the form toy, the team's rules and the fake gh
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "replan-needs-rules: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }
{ grep -v '^\(layout\|spec-path\|spec-publish\):' .vid/tw/settings; printf 'layout: one\nspec-path: upstream/spec\n'; } > "$T/s"; cat "$T/s" > .vid/tw/settings
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
! git diff --quiet -- INVENTORY.md || fail 'ROW-012 could not be reworded'; g commit -qam 'ROW-012 reworded'; pr_copy
rd_() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; RC=0; sh "$CHECKS/replan.sh" ready > "$T/rd" 2>&1 || RC=$?; cp "$T/rd" "$T/out"; [ "$RC" = 0 ] || fail "ready exited $RC: $1"
  sh "$CHECKS/next.sh" triggers > "$T/tr" 2> "$T/out" || fail 'next.sh triggers failed'; grep "^move${TB}implement-replan$TB" "$T/tr" > "$T/mv" || { cp "$T/tr" "$T/out"; fail "implement-replan is not listed: $1"; }; }
says() { grep "^needs${TB}settings${TB}missing${TB}apply${TB}owner$TB" "$T/rd" | grep 'CONTRIBUTING.md' | grep -qF '/vid:vid-mode manual takes stock again' || fail "ready does not say the team's rules changed: $1"
  grep 'CONTRIBUTING.md' "$T/mv" | grep -qF '/vid:vid-mode manual' || { cp "$T/mv" "$T/out"; fail "the implement-replan move does not say it: $1"; }
  grep -q "^warning${TB}rules${TB}-${TB}changed$TB" "$T/tr" || { cp "$T/tr" "$T/out"; fail "the call's own warning is gone: $1"; }; }
quiet() { ! grep -q 'may have changed since ViD read them' "$T/rd" "$T/mv" || fail "the team's rules are said changed: $1"; }
NR="rule${TB}pr${TB}title${TB}^docs${TB}owner"
pr_put "$NR"; rd_ 'a record of no file'; quiet 'a record of no file'
pr_put "source${TB}CONTRIBUTING.md${TB}$PR_SRC
$NR"; rd_ 'its file changed'; says 'its file changed'
RC=0; sh "$CHECKS/replan.sh" scope > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep "^needs${TB}settings$TB" "$T/out" | grep -q CONTRIBUTING.md || fail "scope exited $RC, or does not say it"
{ grep -v '^\(layout\|spec-path\):' .vid/tw/settings; echo 'layout: separate'; } > "$T/s"; cat "$T/s" > .vid/tw/settings; rd_ 'layout: separate'; says 'layout: separate'
pr_put "$NR"; rd_ 'stock taken again'; quiet 'stock taken again'
exit 0
