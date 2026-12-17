#!/bin/sh
# Purpose: selftest case — in GitHub auto, with no repository of their own, ViD's records are in the spec repository, so its name is not
# changed past them (P9-10). On fixtures/records.sh's project: with nothing saved and no plan approved, `planner.sh setup spec-repo`
# takes another name, as before. With the plan approved, or the records saved, another name or "not yet" is refused, naming the
# repository that holds them and the move (state-move), the settings and the setup's record unchanged; the same name in another case
# passes. After state-move, another name is taken and the records stay where they moved. With state-repo: naming the spec repository
# itself, its records stay there whatever spec-repo: says, so another name is taken. In GitHub manual it is taken, as before. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "spec-repo-records: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state
P() { RC=0; sh "$CHECKS/planner.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
at() { sed -n 's/^spec-repo: //p' .vid/tw/settings; }
# held <when>: another name and "not yet" refused, nothing written; the same name in another case passes
held() { cp .vid/tw/settings "$T/s0"; cp .vid/plan/setup "$T/u0"
  for v in owner/other-spec 'not yet'; do P setup spec-repo "$v" --words 'that one'; [ "$RC" = 1 ] || fail "$1: spec-repo $v was taken (exit $RC)"
    grep -qF "setup spec-repo: ViD's private records are in $OLD and would be left there: move them to a repository of their own first (state-move, the vid-connect skill), then name the new one" "$T/out" || fail "$1: the refusal of $v does not say where the records are and the move"
    cmp -s .vid/tw/settings "$T/s0" && cmp -s .vid/plan/setup "$T/u0" || fail "$1: the refused $v changed the settings or the setup's record"; done
  P setup spec-repo Owner/Code-Spec --words 'the same'; [ "$RC" = 0 ] || fail "$1: the same name in another case was refused (exit $RC)"
  cat "$T/s0" > .vid/tw/settings; cat "$T/u0" > .vid/plan/setup; }
rr_project "$T/p" not; P setup spec-repo owner/other-spec --words 'that one'; [ "$RC" = 0 ] && [ "$(at)" = owner/other-spec ] || fail "nothing saved or approved: another name was not taken (exit $RC)"
P setup spec-repo $OLD --words 'back'; [ "$RC" = 0 ] || fail "nothing saved or approved: the name back was not taken (exit $RC)"
printf 'ratified hash=0123456789ab plan=0123456789ab at=2026-11-03T11:00:00Z words=Yes, publish it\n' > .vid/plan/ratified; held approved; rm .vid/plan/ratified
rr_saved && [ -n "$(rr_head $OLD)" ] || fail 'the toy could not save'; held saved
# state-repo: the spec repository itself: the records stay there whatever spec-repo: says
cp .vid/tw/settings "$T/s1"; cp .vid/plan/setup "$T/u1"; printf 'state-repo: %s\n' $OLD >> .vid/tw/settings
sed '/^spec-repo:/d' .vid/tw/settings > "$T/s" ; printf 'spec-repo: %s\n' $OLD >> "$T/s"; cat "$T/s" > .vid/tw/settings
P setup spec-repo owner/other-spec --words 'that one'; [ "$RC" = 0 ] && grep -qx "state-repo: $OLD" .vid/tw/settings || fail "with state-repo: naming the records' place, another spec repository was not taken (exit $RC)"
# GitHub manual: as before
cat "$T/s1" > .vid/tw/settings; cat "$T/u1" > .vid/plan/setup; printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-03T12:00:00Z\n' >> .vid/plan/setup
P setup spec-repo owner/other-spec --words 'that one'; [ "$RC" = 0 ] || fail "GitHub manual: another spec repository was refused (exit $RC)"
# after the move
cat "$T/s1" > .vid/tw/settings; cat "$T/u1" > .vid/plan/setup
G state-move $NEW --words 'yes, move them'; [ "$RC" = 0 ] || fail "the move exited $RC"; H=$(rr_head $NEW); [ -n "$H" ] || fail 'the records did not move'
P setup spec-repo owner/other-spec --words 'that one'; [ "$RC" = 0 ] && [ "$(at)" = owner/other-spec ] && [ "$(rr_head $NEW)" = "$H" ] || fail "after the move another name was not taken (exit $RC)"
echo 'spec-repo-records: ok'
