#!/bin/sh
# Purpose: selftest case — an incorporation's kept work stays good when only other files changed (P9-5). On the writer's toy, in GitHub
# auto and in GitHub manual, a record committed and cited, the work kept; then another file is committed: `incorporate.sh work back`
# puts the work back as it was left, and the next `work keep` is taken, its base the HEAD then. A spec file committed since, or the
# file the work cites: `work keep` and `work back` are refused, naming the file that changed, the kept work and the tree left as they
# were. A record committed since the keep and cited as it stands is taken. A cite by a link to another repository names no file of this one. A base this repository does not hold is refused. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "incorporate-work-head: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy could not be made'; H=$CHECKS/incorporate.sh; W=.vid/decide/incorporate
W1() { RC=0; sh "$H" work "$@" > "$T/out" 2>&1 || RC=$?; }
keep() { W1 keep --record "$C1" --record "$LK" --words 'take all of it' --reached map; }
LK=https://github.com/owner/hub/blob/0123456789abcdef0123456789abcdef01234567/INVENTORY.md
mkdir -p records; printf '# Feed store\n\nOne shared table.\n' > records/a.md; g add -A; g commit -qm 'a record'; C1=$(sh "$H" cite records/a.md)
for M in auto manual; do
  [ "$M" = auto ] || printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
  H0=$(git rev-parse HEAD); printf -- '- **D-004** every run writes one shared table | why: %s | enforced: convention\n' "$C1" >> DECISIONS.md; cp DECISIONS.md "$T/d1"
  keep; [ "$RC" = 0 ] && [ "$(cat $W/base)" = "$H0" ] || fail "$M: the first keep exited $RC"
  # another file committed: put back, and kept on the new HEAD
  git checkout -q -- DECISIONS.md; printf 'a note, %s\n' "$M" > NOTES.txt; g add NOTES.txt; g commit -qm 'a note'; H1=$(git rev-parse HEAD)
  W1 back; [ "$RC" = 0 ] && cmp -s DECISIONS.md "$T/d1" || fail "$M: with another file committed the work was not put back (exit $RC)"
  keep; [ "$RC" = 0 ] && [ "$(cat $W/base)" = "$H1" ] || fail "$M: with another file committed the next keep was refused, or its base is not HEAD (exit $RC)"
  # a record committed since, cited as HEAD holds it
  git checkout -q -- DECISIONS.md; printf 'A second record, %s.\n' "$M" > "records/b-$M.md"; g add records; g commit -qm 'a second record'; H1=$(git rev-parse HEAD); C2=$(sh "$H" cite "records/b-$M.md"); cp "$T/d1" DECISIONS.md
  W1 keep --record "$C1" --record "$C2" --words 'take all of it' --reached map; [ "$RC" = 0 ] && [ "$(cat $W/base)" = "$H1" ] || fail "$M: a record committed since the keep and cited as it stands was refused (exit $RC)"
  # refused <file>: keep and back refused naming the file, nothing changed
  refused() { rm -rf "$T/k"; cp -R $W "$T/k"; for a in keep back; do if [ $a = keep ]; then keep; else W1 back; fi
      [ "$RC" = 1 ] && grep -q "$1 changed" "$T/out" || fail "$M: with $1 committed since, work $a is not refused naming it (exit $RC)"
      ! grep -qE 'INVENTORY.md changed' "$T/out" || fail "$M: a link into another repository was read as a file of this one"
      diff -r "$T/k" $W > "$T/o" 2>&1 && [ -z "$(git status --porcelain -- DECISIONS.md)" ] || fail "$M: a refused work $a changed the kept work or the tree"; done; git reset -q --hard "$H1"; }
  git checkout -q -- DECISIONS.md; printf '\nA line of the PRD.\n' >> PRD.md; g commit -qam 'the PRD'; refused PRD.md
  printf '\nA word more.\n' >> records/a.md; g commit -qam 'the record'; refused records/a.md
  # a base git does not hold
  cp $W/base "$T/b"; echo 0123456789abcdef0123456789abcdef01234567 > $W/base; for a in keep back; do if [ $a = keep ]; then keep; else W1 back; fi
    [ "$RC" = 1 ] || fail "$M: work $a went on over a base this repository does not hold (exit $RC)"; done
  W1 drop; git checkout -q -- .; done
exit 0
