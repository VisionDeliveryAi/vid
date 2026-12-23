#!/bin/sh
# Purpose: selftest case — one person in charge of the spec (SPEC-ON-GITHUB R6; connect.sh start, github.sh in-charge and hand-over), in GitHub
# auto and GitHub manual, on fixtures/records.sh's toy and the home of fixtures/home.sh. No home named: the start as before and one connect home-place: line, one sign-in check, no record. Named: the home
# made after the records are restored, the login that started in charge, said once, saved with the records. Another login's start: ended,
# nothing on GitHub but the lock, which is free after; with --take-over it goes on, the first line as it was. The one it was taken from is
# stopped in turn. A hand-over: told first what becomes readable; refused by one not in charge, for a name that is no person's login, for oneself, and taken back
# when its save is refused; done, its line saved, the lock free, or left to the call that holds it. A claim on the home: this project's own is taken into the record, another
# delivery's ends the start naming it, one with no state repository is asked, one's own login's too, whether home-setup or a save found it.
# A home-setup refused frees the lock. A login that cannot be read ends the start with a home, and only then. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
fail() { echo "in-charge: $M: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
has() { grep -qF -- "$1" "$T/out" || fail "not said: $1"; }; hasno() { ! grep -qF -- "$1" "$T/out" || fail "said: $1"; }
as() { FAKE_GH_LOGIN=$1; export FAKE_GH_LOGIN; }
IC=.vid/tw/in-charge; HOME_=owner/code-vid-home; ST=owner/vid-state; TODAY='20[0-9][0-9]-[01][0-9]-[0-3][0-9]'
HOM=$HOME_; M=auto
proj() { rr_project "$1"; echo "state-repo: $ST" >> .vid/tw/settings; [ "$M" = auto ] || printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-03T10:01:00Z\n' >> .vid/plan/setup; }
name_it() { echo "spec-home: $HOME_" >> .vid/tw/settings; }
# claim <login> [<state repository>]: somebody's in-charge file on the home's own branch, as an opened home or another delivery leaves it; found: one
# that a save of this folder finds, kept for the next start; home_: the home made on GitHub outside this project, private, the spec on its main
claim() { { echo "in-charge $1 since=2026-12-20T09:00:00Z by=$1"; echo "state-repo:${2:+ $2}"; } > "$T/claim"; HR=$(rr_at $HOME_)
  git --git-dir="$HR" update-ref refs/heads/vid/in-charge "$(git --git-dir="$HR" commit-tree "$(printf '100644 blob %s\tin-charge\n' "$(git --git-dir="$HR" hash-object -w "$T/claim")" | git --git-dir="$HR" mktree)" -m opened)"; }
found() { claim "$@"; hm_edit "for $1"; G lock-take s9; G state-save; [ "$RC" = 1 ] && cmp -s "$T/claim" .vid/home-claim || fail "the save did not find $1's claim (exit $RC)"; G lock-free; free "the save that found $1's claim"; gh_wclear; }
home_() { gh repo create $HOME_ --private > /dev/null; git push -q "$(rr_at $HOME_)" HEAD:refs/heads/main; }
free() { [ -z "$(rr_lock $ST)" ] || fail "$1: the lock is held by $(rr_lock $ST)"; }
lines() { grep -c . "$IC" 2>/dev/null || true; }
newest() { tail -n 1 "$IC" | cut -d' ' -f2; }
# stopped <what>: a start ended with the lock free, nothing on GitHub but the lock, and the record as it was
stopped() { [ "$RC" = 1 ] || fail "$1: the start exited $RC"; free "$1"; has 'no lock is held'; hasno 'connect refresh'; hasno 'connect: ready'; ! grep -v ' push refs/heads/vid-state/lock' "$T/gh/writes" | grep -q . || fail "$1: written on GitHub: $(cat "$T/gh/writes")"; }
go() { C start "$@"; [ "$RC" = 0 ] || fail "a start with '$*' exited $RC"; has 'connect: ready'; }
end() { C end; [ "$RC" = 0 ] || fail 'the end was refused'; free 'the end'; }
for M in auto manual; do T=$T0/$M; mkdir "$T"; as ana; proj "$T/p"
  # no home named
  : > "$T/gh/log"; go; [ "$(grep -c '^connect home-place: the spec is kept' "$T/out")" = 1 ] || fail 'no home-place line'; hasno 'connect in-charge'; hasno 'connect spec-home'
  [ "$(grep -c '^gh auth status' "$T/gh/log")" = 1 ] || fail 'the start checked the sign-in more than once'
  [ "$(grep -n '^connect home-place' "$T/out" | cut -d: -f1)" -gt "$(grep -n '^connect access' "$T/out" | tail -n 1 | cut -d: -f1)" ] || fail 'the home-place line stands before the access check'
  [ ! -e "$IC" ] && ! grep -q '^spec-home ' .vid/tw/log && [ "$(git config vid.login)" = ana ] || fail 'with no home: a record, a home, or no login kept'; end
  G hand-over bo --words 'yes'; [ "$RC" = 1 ] || fail 'a hand-over with no home'; has 'has no home of its own'
  # refused, then made; the first login in charge
  name_it; home_; echo false > "$(dirname "$(rr_at $HOME_)")/private"; gh_wclear; C start; stopped 'a home refused'; has 'connect spec-home: not ready'; has 'is not private'; [ ! -e "$IC" ] || fail 'a record with no home'; rm -rf "$(dirname "$(rr_at $HOME_)")"
  go; has "connect spec-home: ViD github: the spec's home $HOME_ made, private"; [ "$(grep -c '^connect in-charge: ana$' "$T/out")" = 1 ] || fail 'the first in charge is not said once'; hasno home-place
  grep -qxE "in-charge ana since=${TODAY}T[0-9:]*Z by=ana words=\"-\"" "$IC" && [ "$(lines)" = 1 ] || fail "the first line: $(cat "$IC")"; end
  go; hasno in-charge; hasno 'connect spec-home'; end; [ "$(grep -c '^spec-home ' .vid/tw/log)" = 1 ] || fail 'a home in use was made again'
  rr_files $ST "$T/saved"; cmp -s "$IC" "$T/saved/tw/in-charge" || fail 'the record is not saved'; L1=$(cat "$IC")
  # another login
  mkdir "$T/q"; cd "$T/q"; as bo; gh_wclear; R0=$(rr_head $ST); C start --state $ST; stopped "another login's start"; grep -qxE "connect in-charge: ana is in charge since $TODAY; no lock is held" "$T/out" || fail 'who is in charge is not said'
  [ "$(cat "$IC")" = "$L1" ] && [ "$(rr_head $ST)" = "$R0" ] || fail 'a start with no yes changed the record'
  C start --take-over ' '; [ "$RC" = 2 ] || fail "a take-over with no words exited $RC"
  go --take-over 'Yes, I take "it" over'; has 'connect in-charge: bo'; [ "$(sed -n 1p "$IC")" = "$L1" ] && [ "$(lines)" = 2 ] || fail 'the earlier line changed'; grep -qxE "in-charge bo since=[^ ]* by=bo words=\"Yes, I take 'it' over\"" "$IC" || fail "the take-over's line: $(cat "$IC")"
  end; go --take-over 'again'; [ "$(lines)" = 2 ] || fail 'one in charge already took over'; end
  cd "$T/p"; as ana; gh_wclear; C start; stopped 'the folder it was taken from'; has 'bo is in charge since'; [ "$(git config vid.login)" = ana ] || fail 'the login kept is not the one signed in'
  # the hand-over
  G hand-over cy --words 'yes'; [ "$RC" = 1 ] || fail 'one not in charge handed over'; has 'bo is in charge since'; free 'a hand-over refused'
  cd "$T/q"; as bo; G hand-over cy; [ "$RC" = 1 ] || fail 'a hand-over with no words'; has "cy will be able to read everything in $ST, from its first day"; has "to: owner/code, owner/code-spec, $HOME_, $ST."
  mkdir -p "$T/gh/users"; echo none > "$T/gh/users/ghost"; echo Organization > "$T/gh/users/acme"
  for n in -x a--b 'a b' ghost acme BO; do G hand-over "$n" --words 'yes'; [ "$RC" = 1 ] || fail "handed over to '$n'"; done; [ "$(lines)" = 2 ] || fail 'a refused hand-over left a line'
  G hand-over bo; has "bo is in charge already, in any folder where they are signed in: /vid:vid-run $ST in an empty folder"; has 'asks nothing about taking it over'
  hm_no $HOME_; G hand-over cy --words 'yes'; hm_yes $HOME_; [ "$RC" = 1 ] && [ "$(lines)" = 2 ] || fail 'a hand-over that was not saved stands'; has 'cy is not in charge yet, as it could not be saved: '; free 'a hand-over not saved'
  G hand-over cy --words 'Yes, cy goes on'; [ "$RC" = 0 ] || fail 'the hand-over was refused'; free 'the hand-over'; [ "$(sed -n 1p "$T/out")" = 'ViD github: cy is in charge from now' ] || fail 'the hand-over does not say who'; has "/vid:vid-run $ST"
  if [ "$M" = manual ]; then has /vid:vid-next; else hasno /vid:vid-next; fi
  grep -qxE 'in-charge cy since=[^ ]* by=bo words="Yes, cy goes on"' "$IC" || fail "its line: $(cat "$IC")"; rr_files $ST "$T/saved"; cmp -s "$IC" "$T/saved/tw/in-charge" || fail 'the hand-over is not saved'
  gh_wclear; C start; stopped 'the folder it was handed from'; has 'cy is in charge since'
  cd "$T/p"; as cy; go; hasno 'connect in-charge'; G hand-over ana --words 'back'; [ "$RC" = 0 ] && [ -n "$(rr_lock $ST)" ] || fail "a hand-over inside a call did not leave the call its lock (exit $RC)"; end; [ "$(newest)" = ana ] || fail 'the hand-over inside a call'
  # a login that cannot be read
  as '('; G in-charge; [ "$RC" = 1 ] || fail "an unread login exited $RC"; has unread; gh_wclear; C start; stopped 'an unread login'; has 'could not be read'
  : > "$T/gh/auth-fail"; G in-charge; [ "$RC" = 1 ] || fail 'a failed sign-in'; has unread; has 'not logged into any'; rm "$T/gh/auth-fail"
  sed '/^spec-home:/d' .vid/tw/settings > "$T/s"; cp .vid/tw/settings "$T/s0"; cat "$T/s" > .vid/tw/settings; go; end; cat "$T/s0" > .vid/tw/settings
  as ana; G in-charge; [ "$(cat "$T/out")" = 'me ana' ] || fail 'in-charge of the one in charge'; as bo; G in-charge; grep -qxE 'other ana 20[^ ]*Z' "$T/out" || fail 'in-charge of another'
  # a claim a save found, of each kind, in a home in use
  as ana; K=$(lines); found ana; C start; stopped 'the same login, from another folder'; has 'ana is in charge since 2026-12-20;'; [ "$(lines)" = "$K" ] || fail 'a claim taken unasked'
  go --take-over 'mine too'; [ "$(lines)" = $((K + 2)) ] && [ "$(newest)" = ana ] && grep -qx 'in-charge ana since=2026-12-20T09:00:00Z by=ana words="-"' "$IC" || fail "the claim's lines are not under the take-over's: $(cat "$IC")"; end; go; hasno in-charge; end
  found dee owner/other-state; C start --take-over 'yes'; stopped "another delivery's home"; has 'connect in-charge: dee runs the delivery since 2026-12-20: ask them for your change, or go on with it by /vid:vid-run owner/other-state; no lock is held'
  found ANA Owner/Vid-State; go; [ "$(lines)" = $((K + 3)) ] || fail "this delivery's own claim is not in the record"; end
  # home-setup finds it, in a folder with no record
  mk() { cd "$T"; rm -rf "$T/p2" "$T/gh/repos"; proj "$T/p2"; as ana; go; end; name_it; home_; }   # its state repository made by an earlier start, with no home named
  mk; claim ana; gh_wclear; C start; stopped 'a home opened to plan it'; [ ! -e "$IC" ] || fail 'a record with no yes'; go --take-over 'yes'; [ "$(lines)" = 2 ] && [ "$(newest)" = ana ] || fail 'the opened home is not taken over'; has 'connect spec-home:'; end
  mk; claim dee owner/other-state; gh_wclear; C start; stopped "another delivery's home, found when made"; has 'dee runs the delivery'
  mk; claim ana $ST; go; [ "$(lines)" = 1 ] || fail "a home left by this delivery's own start cut off"; has 'connect spec-home:'; end
  mk; claim dee $ST; gh_wclear; C start; stopped "this delivery's home, claimed by another login"; has 'dee is in charge since 2026-12-20;'
done
echo 'in-charge: ok'
