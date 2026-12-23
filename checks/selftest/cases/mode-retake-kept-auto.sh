#!/bin/sh
# Purpose: selftest case — a take-stock in GitHub auto asks only what is new (FB-3 C4). The toy switched to GitHub manual and back to
# auto: the switch is refused with no words. A take-stock in auto with nothing changed and no words records it, says `ratified-kept`,
# writes no ratification and no second `publish-approved`; `--words` ratifies afresh and records it; a plan changed since asks again.
# The flags the last ratification let through (a plan flagged before a landing) refuse neither a take-stock nor a switch either way, said
# in one line and kept with the new ratification; one added since refuses. Env: CHECKS.
# selftest-reads: the whole tree — a copy of every script of checks/, with one court added
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "mode-retake-kept-auto: $*" >&2; cat "$T/mo" >&2 2>/dev/null; exit 1; }
mode_() { sh -c '. "$1/lib.sh"; ghmode' x "$CHECKS"; }
auto_() { MN_RC=0; sh "$CHECKS/mode.sh" auto --register "$T/register" --review "$T/review" "$@" > "$T/mo" 2>&1 || MN_RC=$?; }
pa() { grep -c '^publish-approved ' .vid/metrics-events || :; }
mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'
[ "$MN_RC" = 0 ] || fail "the switch to manual exited $MN_RC"
auto_; [ "$MN_RC" = 1 ] && [ "$(mode_)" = manual ] || fail "the switch to auto with no words exited $MN_RC"
auto_ --words 'yes, back to auto'; [ "$MN_RC" = 0 ] && [ "$(mode_)" = auto ] || fail "the switch to auto exited $MN_RC"
cp .vid/plan/ratified "$T/ra"; P0=$(pa)
auto_
[ "$MN_RC" = 0 ] && grep -qx 'mode: GitHub auto, re-taken' "$T/mo" && grep -q '^ratified-kept ' "$T/mo" || fail "the take-stock in auto with nothing changed exited $MN_RC, or asked"
cmp -s .vid/plan/ratified "$T/ra" && [ "$(pa)" = "$P0" ] || fail 'a kept ratification was written again, or approved to publish again'
grep -q '^mode-retake .* ratified-kept=' .vid/metrics-events || fail 'no event says the ratification was kept'
auto_ --words 'yes, once more'
[ "$MN_RC" = 0 ] && [ "$(pa)" = $((P0 + 1)) ] && [ "$(grep -c . .vid/plan/ratified)" = "$(($(grep -c . "$T/ra") + 1))" ] || fail "in the owner's words the take-stock did not ratify afresh ($MN_RC)"
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^step S05 | name: synonym-aware search/step S05 | name: synonym-aware search, its own step/' > "$T/b"
auto_ --plan "$T/b"
[ "$MN_RC" = 1 ] && grep -q 'the page is written' "$T/mo" || fail "a plan changed since is not asked ($MN_RC)"
# a plan that stood with flags its ratification let through: a copy of checks/ whose planner.sh flags two rows, and one more once a file says so
auto_ --plan "$T/b" --words 'yes, with the new name'; [ "$MN_RC" = 0 ] || fail "the renamed plan was not ratified ($MN_RC)"
C0=$CHECKS; mkdir "$T/ck"; cp "$C0"/*.sh "$T/ck/"; for d in lib hooks; do [ ! -d "$C0/$d" ] || cp -R "$C0/$d" "$T/ck/"; done; for f in records-version lawfiles; do [ ! -f "$C0/$f" ] || cp "$C0/$f" "$T/ck/"; done
awk '{ print } index($0, "mv \"$T/fl0\" \"$T/flags\"") { n++; print "  printf \"newcourt ROW-001 — flagged\\nnewcourt ROW-005 — flagged\\n\" >> \"$T/flags\"; [ ! -f .vid/late ] || echo \"latecourt ROW-011 — flagged\" >> \"$T/flags\"" } END { exit n != 1 }' "$C0/planner.sh" > "$T/ck/planner.sh" || fail 'planner.sh holds no one place for a court'
CHECKS=$T/ck; F=.vid/plan/ratified-flags; printf 'newcourt ROW-001 — flagged\nnewcourt ROW-005 — flagged\n' > "$T/fl"
auto_ --words 'yes'; [ "$MN_RC" = 1 ] && grep -q 'newcourt ROW-001' "$T/mo" || fail "a flag nobody let through is not refused ($MN_RC)"
cp "$T/fl" $F
auto_ --words 'yes, as it stands'; [ "$MN_RC" = 0 ] && cmp -s $F "$T/fl" && grep -q '^flagged before: 2 flag(s) .*newcourt ROW-001' "$T/mo" || fail "the take-stock is refused on flags let through before, or loses them ($MN_RC)"
mn_switch --applied "$AP" --devagent 'it is stopped' --words 'yes, manual'; [ "$MN_RC" = 0 ] && [ "$(mode_)" = manual ] || fail "the switch to manual is refused on flags let through before ($MN_RC)"
auto_ --words 'yes, auto'; [ "$MN_RC" = 0 ] && [ "$(mode_)" = auto ] && cmp -s $F "$T/fl" || fail "the switch to auto is refused on flags let through before ($MN_RC)"
: > .vid/late; auto_ --words 'yes'; [ "$MN_RC" = 1 ] && grep -q '^    latecourt' "$T/mo" && ! grep -q '^    newcourt' "$T/mo" || fail "a flag added since does not refuse, alone ($MN_RC)"
echo 'mode-retake-kept-auto: ok'
