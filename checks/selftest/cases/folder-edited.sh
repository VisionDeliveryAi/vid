#!/bin/sh
# Purpose: selftest case — a publish into the team's folder names each file it replaces that somebody edited there (SPEC-ON-GITHUB R9), and
# no other. On the form fixture's toy (fixtures/form.sh), GitHub manual, `layout: one`, `spec-path: upstream/vid`, `spec-stamp: STAMP`,
# the folder on main holding the team's own README, PRD.md and STAMP: the first publish names PRD.md and STAMP, in its pull request's
# body, after ViD's text, and in one line of its output. Merged, the next publishes name nothing: one not merged, one replaced, one
# after them. An edit is named, and so are a file the team set back to an older export's and such a file the spec then dropped, which the
# publish deletes; a dropped file the team rewrote stays and is not named. The team's own pull request that ViD read (by=hand) counts
# once it is merged, not while it is open, and its stamp is not judged, but a stamp set later is. A pull request published twice counts by its newest folder. A failed read of a pull
# request's state leaves the call unfinished, nothing posted. Twelve edits: ten names, then `and 2 more`. Under the team's rules
# (a section, a trailer) the paragraph stands where the form puts ViD's text, and the trailer stays the last line, as git reads it.
# GitHub auto (the ticket writer's toy): `round.sh next` prints the line, once. Env: CHECKS.
# selftest-limit: 1200 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0/man; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/post-rules.sh"
fail() { echo "folder-edited: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; C=$T/code.git; TB=$(printf '\t')
PRE="These files were changed in this folder since ViD last wrote them. Merging replaces the changes; they stay in this repository's history. To bring one into the spec, tell the person in charge of it: "
fm_toy "$T/toy" || fail 'the toy could not be made'
key() { grep -v "^$1:" .vid/tw/settings > "$T/s" || :; echo "$1: $2" >> "$T/s"; cat "$T/s" > .vid/tw/settings; }
key layout one; key spec-path upstream/vid; key spec-stamp STAMP
D=$T/dev/upstream/vid; mkdir -p "$D"
tg() { git -C "$T/dev" -c user.name=team -c user.email=team@example.invalid "$@" > /dev/null 2>&1 || fail "the team's clone: $*"; }
team() { tg add -A; tg commit -qm "$1"; tg push -q origin main; }   # the team's commit on main
# spec <why>: the spec's change committed and exported
spec() { echo "$1" >> PRD.md; g add -A; g commit -qm "$1"; git rev-parse HEAD > .vid/tw/applied; sh "$GS" spec-export > "$T/out" 2>&1 || fail "the export after '$1' failed"; E=$(awk '$1 == "export" { v = $2 } END { print v }' .vid/tw/log); }
sp() { gh_wclear; RC=0; sh "$GS" spec-publish > "$T/out" 2>&1 || RC=$?; P=$(sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1); }
merge() { gh pr merge "$P" -R owner/code --merge > /dev/null || fail "the fake could not merge #$P"; tg pull -q origin main; }
# names <scene> <paths>: published, the body and the output naming those alone; '' none
names() { [ "$RC" = 0 ] || fail "$1: the publish exited $RC"; B=$FAKEGH/prs/$P/body
  if [ -z "$2" ]; then ! grep -q 'These files were changed' "$B" && ! grep -q 'replaces files edited' "$T/out" || { cat "$B" >> "$T/out"; fail "$1: a file nobody edited is named"; }; return 0; fi
  grep -qxF -- "$PRE$2" "$B" || { cat "$B" >> "$T/out"; fail "$1: the pull request's body does not name $2 alone"; }
  [ "$(grep 'replaces files edited' "$T/out")" = "ViD github: replaces files edited in ${3:-upstream/vid}: $2" ] || fail "$1: the output does not name $2 alone"; }

# a first publish, over files that were there before ViD
echo 'ours' > "$D/README.md"; echo 'an old spec' > "$D/PRD.md"; echo 'ours' > "$D/STAMP"; team 'the folder before ViD'
mkdir -p design; for i in 01 02 03 04 05 06 07 08 09 10 11 12; do echo "screen $i" > "design/$i.md"; done; echo one > design/a.md; echo one > design/b.md; echo one > design/c.md; spec 'the first'; E1=$E
sp; names 'a first publish' 'PRD.md, STAMP'; [ "$(tail -n 1 "$B")" = "${PRE}PRD.md, STAMP" ] && [ "$(sed -n 3p "$B")" = 'Merge it before working on a ticket that quotes this export. ViD merges nothing.' ] || fail "the paragraph is not after ViD's text"
merge
# nobody edited: one merged, one not, one more after it
echo two > design/a.md; echo two > design/c.md; spec 'the second'; sp; names 'a second publish, nobody edited' ''; merge
spec 'the third'; sp; names 'a third publish' ''; P3=$P; spec 'a skipped one'; echo three > design/c.md; spec 'the fourth'; sp; names 'after a publish not merged and one skipped' ''
[ "$P" != "$P3" ] && [ "$(cat "$FAKEGH/prs/$P3/state")" = CLOSED ] || fail 'the scene is wrong: the third publish was not replaced'
# an edit; a file set back to the first export's; a state that cannot be read
echo 'our words' >> "$D/PRD.md"; echo one > "$D/design/c.md"; echo 'ours again' > "$D/README.md"; team 'an edit and a file set back'
spec 'the fifth'; mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\ncase "$1 $2 $*" in "pr view "*"--json state --jq .state") if [ -f "%s/down" ]; then echo "a 502" >&2; exit 1; fi ;; esac\nexec "%s/bin/gh-fake" "$@"\n' "$T" "$T" > "$T/bin/gh"; chmod +x "$T/bin/gh"
touch "$T/down"; sp; rm -f "$T/down"; [ "$RC" = 5 ] && grep -q 'the state of pull request #[0-9]* could not be read.*a 502' "$T/out" && [ ! -s "$FAKEGH/writes" ] || fail "a state that cannot be read: exit $RC, or something was posted"
sp; names 'an edit and a file set back' 'PRD.md, design/c.md'; merge
# dropped by the spec: a file set back to the first export's, which the publish deletes, and one the team rewrote, which stays
echo one > "$D/design/a.md"; echo 'all ours' > "$D/design/b.md"; team 'two files of the design'
git rm -q design/a.md design/b.md; spec 'two files dropped'; sp; names 'a deleted file set back, and one rewritten' 'design/a.md'
BC=$(git --git-dir="$C" rev-parse "refs/heads/$(cat "$FAKEGH/prs/$P/head")"); ! git --git-dir="$C" cat-file -e "$BC:upstream/vid/design/a.md" 2> /dev/null && git --git-dir="$C" cat-file -e "$BC:upstream/vid/design/b.md" || fail 'the scene is wrong: design/a.md stayed, or design/b.md is gone'
merge
# the team's own pull request, read by ViD: open it counts for nothing, merged it is the last export there, whatever its stamp's form
spec 'a hand publish'; tg checkout -q -b team/spec; git --git-dir=.vid/spec.git archive "$E" | tar -x -C "$D"; echo 'our stamp' > "$D/STAMP"; tg add -A; tg commit -qm 'the spec by hand'; tg push -q origin team/spec
N=$(gh pr create -R owner/code --head team/spec --base main --title 'docs: the spec' --body ours | sed 's|.*/||'); git --git-dir="$C" update-ref "refs/pull/$N/head" "$(git --git-dir="$C" rev-parse refs/heads/team/spec)"; tg checkout -q main
key spec-publish hand; RC=0; sh "$GS" spec-publish "#$N" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -q "^spec-published pr=$N .* by=hand" .vid/tw/log || fail "the team's pull request was not read ($RC)"
key spec-publish vid; spec 'after an open one by hand'; sp; names 'an open publish by hand' ''
gh pr merge "$N" -R owner/code --merge > /dev/null || fail "the fake could not merge #$N"; tg pull -q origin main; echo 'late words' >> "$D/design/01.md"; team 'an edit after the hand publish'
spec 'after a merged one by hand'; sp; names 'a merged publish by hand' 'design/01.md'; merge
# a stamp set after a hand publish that had none: the team's file of that name is replaced, so named
key spec-stamp STAMP2; echo 'ours' > "$D/STAMP2"; team 'a file of the team'; sed 's/ stamp=[^ ]* / stamp=- /' .vid/tw/log > "$T/lg"; echo "spec-published pr=- export=$(printf %.12s "$E") path=upstream/vid stamp=- at=2026-12-01T09:00:00Z by=hand" >> "$T/lg"; cat "$T/lg" > .vid/tw/log
spec 'a stamp named later'; sp; names 'a stamp set after a hand publish without one' 'STAMP2'; merge   # STAMP2 from here on
# one pull request published twice, its first folder left out of it: merged, the first folder still holds the export before
key spec-path upstream/two; spec 'into another folder'; sp; names 'another folder' ''; P7=$P; key spec-path upstream/vid; sp; [ "$P" = "$P7" ] || fail 'the scene is wrong: the pull request was not reused'; names 'the same pull request, back into the folder' ''; merge
mkdir -p "$T/dev/upstream/two"; echo 'ours' > "$T/dev/upstream/two/PRD.md"; team 'the other folder'
key spec-path upstream/two; spec 'into the other folder again'; sp; names 'a folder its pull request left out' 'PRD.md' upstream/two; key spec-path upstream/vid
# twelve edits, under the team's rules: a section and a trailer
for i in 01 02 03 04 05 06 07 08 09 10 11 12; do echo 'ours' >> "$D/design/$i.md"; done; team 'twelve edits'
mkdir -p forms; printf '# {vid-title}\n\n## Summary\n\n{vid-body}\n\n## Risk\n\nNone.\n' > forms/pr.md; pr_copy; printf 'Each pull request ends Refs: #N.\n' >> .vid/tw/rules-src/CONTRIBUTING.md
printf 'Refs: #N\n' >> .vid/tw/rules-src/CONTRIBUTING.md; S="source${TB}CONTRIBUTING.md${TB}$(git hash-object .vid/tw/rules-src/CONTRIBUTING.md)"; spec 'the forms'
pr_put "$S
rule${TB}pr${TB}section${TB}Risk${TB}CONTRIBUTING.md
rule${TB}pr${TB}trailer${TB}Refs: #{issue}${TB}CONTRIBUTING.md${TB}Refs: #N
form${TB}pr${TB}forms/pr.md"
sp; names 'twelve edits' 'design/01.md, design/02.md, design/03.md, design/04.md, design/05.md, design/06.md, design/07.md, design/08.md, design/09.md, design/10.md and 2 more'
I=$(sed -n "s/^spec-ticket pr=$P issue=\([0-9]*\) .*/\1/p" .vid/tw/log | tail -n 1); [ -n "$I" ] && [ "$(git interpret-trailers --parse < "$B")" = "Refs: #$I" ] && [ "$(tail -n 1 "$B")" = "Refs: #$I" ] || { cat "$B" >> "$T/out"; fail "the team's trailer is not the last line, as git reads it"; }
[ "$(grep -n '^These files' "$B" | cut -d: -f1)" -lt "$(grep -n '^## Risk$' "$B" | cut -d: -f1)" ] || fail "the paragraph is not where the form puts ViD's text"

# GitHub auto: the round prints the line, once
T=$T0/auto; mkdir -p "$T"; tw_toy "$T/toy"; key layout one; key spec-path upstream/vid
git init -q --bare "$T/e.git"; git -C "$T/e.git" symbolic-ref HEAD refs/heads/main; echo "$T/e.git" > "$T/gh/remote"
git clone -q "$T/e.git" "$T/d" 2>/dev/null; git -C "$T/d" checkout -q -b main 2>/dev/null || :; mkdir -p "$T/d/upstream/vid"; echo 'an old spec' > "$T/d/upstream/vid/PRD.md"
git -C "$T/d" add -A; git -C "$T/d" -c user.name=a -c user.email=a@b commit -qm x; git -C "$T/d" push -q origin main 2>/dev/null
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
sh "$GS" spec-export > "$T/out" 2>&1 || fail 'the export failed'; tw_ready || fail 'the steps were not made ready for the round'
L='ViD github: replaces files edited in upstream/vid: PRD.md'
sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'next failed'; [ "$(grep -cxF "$L" "$T/out")" = 1 ] || fail 'the round does not print the line'
P=$(sed -n 's/^spec-published pr=\([0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1); grep -qxF "${PRE}PRD.md" "$FAKEGH/prs/$P/body" || fail "GitHub auto: the pull request's body does not name PRD.md"
sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'the next next failed'; ! grep -q 'replaces files edited' "$T/out" || fail 'the round prints the line again'
exit 0
