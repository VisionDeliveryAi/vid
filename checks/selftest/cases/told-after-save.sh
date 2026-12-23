#!/bin/sh
# Purpose: selftest case — the dev side hears of a commit only once the spec is saved in its home (SPEC-ON-GITHUB R5): the export and a fact
# told to its tickets, on the ticket writer's toy (fixtures/tw-toy.sh), in GitHub auto with separate repositories and in GitHub manual with one.
# A save that is refused: the export is refused with its reason, nothing exported, and it goes out once at the next call, the spec saved before the
# push; `decisions.sh` says its own export failed, as for any. An export with nothing to change saves nothing and is never refused. In GitHub
# manual a fact is not told while the save is refused, and stays owed; then it is told once, after the save; with none owed nothing is saved. A project with
# no home named calls no home-save. The withdrawn asks: told-after-save-land.sh. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/told.sh"; M=auto; CK0=$CHECKS
fail() { echo "told-after-save: $M: $*" >&2; cat "$T/out" "$T/posted" 2> /dev/null | tail -n 12 >&2; exit 1; }
gs() { RC=0; sh "$CHECKS/github.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; ds() { RC=0; sh "$CHECKS/decisions.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
edit() { echo "$1" >> PRD.md; g commit -qam "$1"; [ "$M" = auto ] || git rev-parse HEAD > .vid/tw/applied; }
nexp() { grep -c '^export .* state=\(pushed\|local\) ' .vid/tw/log || :; }; ncom() { ls "$T/gh/issues/$1/comments" 2>/dev/null | grep -c . || :; }
WHY='the spec is not saved on GitHub yet: the records could not be pushed to owner/shop-state'
for M in auto manual; do T=$T0/$M; mkdir "$T"; CHECKS=$CK0; ts_checks; tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'no toy'
  sed 's/^open-tickets:.*/open-tickets: 3/' .vid/tw/settings > "$T/st"; cat "$T/st" > .vid/tw/settings; mkdir -p .vid/round .vid/decide
  tw_skel || fail 'the skeleton round failed'; tw_start S02 && tw_post step S02 || fail "S02's ticket failed"; A=$TW_N
  # no home named: no save
  edit 'before a home'; gs spec-export; [ "$RC" = 0 ] && ! grep -q 'records saved' "$T/out" || fail "an export with no home named saved, or failed ($RC)"
  if [ "$M" = manual ]; then grep -v '^spec-repo:' .vid/tw/settings > "$T/st"; { cat "$T/st"; printf 'layout: one\nspec-path: docs/specs\n'; } > .vid/tw/settings
    printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; gs spec-export; [ "$RC" = 0 ] || fail "no first export in the project ($RC)"; fi
  ts_home; [ "$M" = manual ] || ts_spec "$(ts_at owner/code-spec)"
  # the export
  edit 'one more line'; ts_no; n=$(nexp); s=$(ts_saves); gs spec-export
  [ "$RC" = 1 ] && [ "$(tail -n 1 "$T/out")" = "ViD github: refused — $WHY" ] || fail "an export whose spec is not saved is not refused with the reason ($RC)"
  [ "$(nexp)" = "$n" ] && [ ! -s "$T/posted" ] || fail 'it was exported all the same'
  ts_yes; gs spec-export; [ "$RC" = 0 ] && [ "$(nexp)" = $((n + 1)) ] && [ "$(ts_saves)" = $((s + 1)) ] || fail "the export held is not made, or not after one save ($RC, $(ts_saves) of $s)"
  [ "$M" = manual ] || [ "$(cat "$T/posted")" = 'push yes' ] || fail 'the export was not pushed once, after the save'
  ts_no; echo 'a note' >> .vid/decide/note; gs spec-export; [ "$RC" = 0 ] && grep -q 'changes nothing' "$T/out" || fail "an export with nothing to change was refused ($RC)"; ts_yes; [ "$(ts_saves)" = $((s + 1)) ] || fail 'an export with nothing to change saved'
  # a fact
  : > "$T/posted"; a0=$(ncom "$A"); ts_no; ds add "$A" --label fact 'the feed answers at most 60 times a minute' ROW-001; [ "$RC" = 0 ] || fail "the fact was not recorded ($RC)"
  D=$(sed -n 's/^decision \(D-[0-9]*\).*/\1/p' "$T/out")
  if [ "$M" = auto ]; then grep -qxF "decisions export failed: ViD github: refused — $WHY" "$T/out" || fail 'its export did not fail as any does'; [ ! -s "$T/posted" ] || fail 'exported all the same'
    ts_yes; gs spec-export; [ "$RC" = 0 ] && [ "$(cat "$T/posted")" = 'push yes' ] || fail 'the next call does not export it once, after the save'
  else grep -qx "fact unsaid #$A $D" "$T/out" && [ "$(ncom "$A")" = "$a0" ] && [ ! -s "$T/posted" ] || fail 'the fact was told before the save'
    grep -q "^$D	$A	owed\$" .vid/decide/facts || fail 'the fact is not owed any more'
    ds record; [ "$(ncom "$A")" = "$a0" ] || fail 'told by the next round, the save still refused'; ts_yes; s=$(ts_saves); ds record
    [ "$(ncom "$A")" = $((a0 + 1)) ] && [ "$(cat "$T/posted")" = "$A yes" ] && [ "$(ts_saves)" = $((s + 1)) ] || fail 'the fact is not told once, after the save'
    ts_no; echo 'a note' >> .vid/decide/note; ds record; ts_yes; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ "$(ncom "$A")" = $((a0 + 1)) ] && [ "$(ts_saves)" = $((s + 1)) ] || fail 'with no fact owed something was said, told or saved'; fi
  cd "$T0"; done
echo "told-after-save: ok ($TS home-save)"
