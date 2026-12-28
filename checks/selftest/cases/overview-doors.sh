#!/bin/sh
# Purpose: selftest case — where the page appears (INIT-PHASES R8, R17). `pages.sh for` a stop prints the overview first, then the pages as before and one line that hands the owner the
# overview alone; with no OVERVIEW.md nothing of it, but by its name what is missing. The connect of a spec folder, and a round's step, make the page again after a change, without a word; a page that
# cannot be made is one line there, once, and the connect goes on. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-doors: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
[ -d "$CHECKS/../templates/overview-page" ] || { echo 'needs templates/overview-page/'; exit 77; }
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
( . "$CHECKS/selftest/fixtures/pages-toy.sh"; pg_full "$T/pg"; S=$CHECKS/pages.sh
sh "$S" for 9 > "$T/out" 2>&1; ! grep -qi overview "$T/out" || fail 'the overview without OVERVIEW.md'; sh "$S" overview > "$T/out" 2>&1 || :; grep -q 'there is no OVERVIEW.md' "$T/out" || fail 'by its name: not what is missing'
sh "$S" for 9 > "$T/o1" 2>&1; printf '# x\n\n## product\nname: Jobs\nline: One mail a day.\n' > OVERVIEW.md; git add OVERVIEW.md; git -c user.name=a -c user.email=a@b.invalid commit -qm x; sh "$S" for 9 > "$T/out" 2>&1 || fail 'for 9'
grep '^page: ' "$T/out" > "$T/p"; head -n 1 "$T/p" | grep -q '^page: JobDigest: the overview | .*/\.vid/pages/overview/index\.html' || fail 'the overview is not the first page'; sed 1d "$T/p" | sed 's/|.*//' > "$T/p2"; grep '^page: ' "$T/o1" | sed 's/|.*//' | cmp -s - "$T/p2" || fail 'the other pages changed'
grep -q '^Hand the owner the overview; the other pages only when they ask' "$T/out" || fail 'no line that hands over the overview alone' ) || exit 1
. "$CHECKS/selftest/fixtures/overview-toy.sh"; ov_toy "$T/toy"; cn() { RC=0; sh "$CHECKS/connect.sh" "$@" > "$T/out" 2> "$T/err" || RC=$?; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
ch_project auto; printf '# x\n\n## product\nname: X\nline: y\n' > OVERVIEW.md; git add OVERVIEW.md; ch_quick 'texts for people'; git push -q "$HOMR" HEAD:main; ch_open "$T/w" ben
cn start; [ "$RC" = 0 ] && grep -qx 'connect: ready' "$T/out" || fail 'the connect of the spec folder'; [ -f .vid/pages/overview/data.js ] || fail 'no page after the connect'; cp "$T/out" "$T/o0"; cp .vid/pages/overview/stamp.js "$T/st"
cn end; [ "$RC" = 0 ] && cmp -s .vid/pages/overview/stamp.js "$T/st" || fail 'the end makes the page for nothing'
sed 's/^line: y/line: z/' OVERVIEW.md > "$T/o"; cp "$T/o" OVERVIEW.md; cn end; ! grep -qi overview "$T/out" && ! cmp -s .vid/pages/overview/stamp.js "$T/st" || fail 'the end after a change: not made again, or not quiet'
rm -rf .vid/pages/overview; echo x > .vid/pages/overview; cn start; [ "$RC" = 0 ] && grep -qx 'connect: ready' "$T/out" && [ "$(grep -c '^ViD overview: the page was not made' "$T/out")" = 1 ] || fail "a page that cannot be made (exit $RC)"
cn start; [ "$RC" = 0 ] && ! grep -q '^ViD overview' "$T/out" || fail 'the failure is said again'
# the end of a round's step makes it again too, and says nothing of it
( mkdir "$T/r"; T=$T/r; cd "$T"; . "$CHECKS/selftest/fixtures/tw-toy.sh"; tw_toy "$T/toy"; GS=$CHECKS/github.sh; sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'; tw_ready || fail 'the steps are not ready'
  printf '# x\n\n## product\nname: X\nline: y\n' > OVERVIEW.md; git add OVERVIEW.md; git -c user.name=a -c user.email=a@b.invalid commit -qm x; sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step'; [ -f .vid/pages/overview/data.js ] || fail 'the step made no page'; ! grep -qi overview "$T/out" || fail 'the step speaks of the page' ) || exit 1
exit 0
