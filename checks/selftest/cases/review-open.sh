#!/bin/sh
# Purpose: selftest case — a round of review opened on GitHub (SPEC-ON-GITHUB part 2, R2). After the pages and the owner's yes: a private repository, an
# empty first commit on main, the pages on review/1 in one commit, one pull request, its title and its body's first line S-10's. Refused, with nothing on
# GitHub: no pages, pages changed since they were shown, no yes, a past date, the repositories the project uses (home, state, spec, code, the early copy's),
# one that is not private, one with a branch or a tag that no round here put there, a round still open. Stopped after each push or write, a repeat ends with one
# commit and one pull request. The second round goes in the same repository and shows only what is new; every call names that repository alone. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN SPC 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT; export HOME="$T/home" VID_NET_WAIT=0; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "review-open: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/pages-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/spec-review.sh"
sr_project "$T/toy"; g() { git --git-dir="$RF/remote.git" "$@"; }
quiet() { [ "$RC" = 1 ] && [ ! -s "$T/gh/writes" ] && [ ! -d "$RF" ] || fail "$1: not refused, or something reached GitHub"; }
S open --repo "$RV" --until 2099-01-31 --words yes; quiet 'no pages'
S pages --look-at "$T/look"; [ "$RC" = 0 ] || fail 'the pages were not made'
S open --repo "$RV" --until 2099-01-31 --words ' '; quiet 'no yes'; grep -q "owner's yes" "$T/out" || fail 'no yes is not said'
S open --repo "$RV" --until 2020-01-31 --words yes; quiet 'a past date'; S open --repo "$RV" --until soon --words yes; quiet 'no date'
echo more >> .vid/tw/reviews/1/pages/product.md; S open --repo "$RV" --until 2099-01-31 --words yes; quiet 'a page changed since it was shown'; S pages --look-at "$T/look"
mkdir -p .vid/tw; printf 'repo: owner/code\nspec-repo: owner/shop-spec\nstate-repo: owner/shop-state\nspec-home: owner/shop-home\n' > .vid/tw/settings; git config vid.copy owner/shop-copy
for x in owner/code owner/shop-spec Owner/Shop-State owner/shop-home owner/shop-copy; do S open --repo $x --until 2099-01-31 --words yes; quiet "$x"; grep -q 'something else' "$T/out" || fail "$x: refused for another reason"; done
git config --unset vid.copy; rm .vid/tw/settings
gh repo create "$RV" --private > /dev/null; : > "$T/gh/writes"; echo false > "$RF/private"
S open --repo "$RV" --until 2099-01-31 --words yes; [ "$RC" = 1 ] && [ ! -s "$T/gh/writes" ] && grep -q 'not private' "$T/out" || fail 'one that is not private was used'; echo true > "$RF/private"
E=$(git commit-tree "$(git hash-object -w -t tree /dev/null)" -m older); H=$RF/remote.git/hooks/update; mv "$H" "$T/hook"
for r in refs/heads/older refs/tags/v1; do git push -q "$RF/remote.git" "$E:$r"; S open --repo "$RV" --until 2099-01-31 --words yes; [ "$RC" = 1 ] && [ ! -s "$T/gh/writes" ] && grep -q 'holds branches or tags' "$T/out" || fail "one with $r was used"; g update-ref -d $r; done; mv "$T/hook" "$H"
rm -rf "$RF"
# whole
: > "$T/gh/writes"; : > "$T/gh/log"; S open --repo "$RV" --until 2099-01-31 --words 'yes, "send" it'; [ "$RC" = 0 ] || fail 'not opened'
[ "$(cat "$T/gh/writes")" = "$RV repo create
$RV push refs/heads/main
$RV push refs/heads/review/1
$RV pr create" ] || { cp "$T/gh/writes" "$T/out"; fail 'the writes are not the four'; }
[ "$(cat "$RF/private")" = true ] && [ -z "$(g ls-tree main)" ] && [ "$(g rev-list --count main)" = 1 ] && [ "$(g rev-list --count main..review/1)" = 1 ] || fail 'main is not one empty commit, or the pages not one'
[ "$(g ls-tree --name-only review/1 | tr '\n' ' ')" = 'README.md architecture.md product.md stages.md ' ] && [ "$(g log --format='%an %ae %cn' review/1 | sort -u)" = 'ViD vid@export.invalid ViD' ] || fail 'the branch holds other files, or names a person'
for p in README architecture product stages; do g show "review/1:$p.md" | cmp -s - .vid/tw/reviews/1/pages/$p.md || fail "$p.md is not as shown"; done
L="vid: review 1 of the spec at $(git rev-parse HEAD | cut -c1-12), until 2099-01-31"; [ "$(cat "$RF/prs/1/title")" = "$L" ] && [ "$(sed -n 1p "$RF/prs/1/body")" = "$L" ] || fail "the pull request does not open with S-10's line"
grep -q 'Is the daily digest' "$RF/prs/1/body" && grep -q 'pull/1$' "$T/out" || fail 'the description, or the address printed'
grep -v "auth status\|$RV\|api graphql\|api user" "$T/gh/log" > "$T/x" && { cp "$T/x" "$T/out"; fail 'a call names no review repository'; }
grep -rl 'send' "$RF/prs" "$RF/issues" > "$T/x" 2>/dev/null && fail "the owner's words went out"
S open --repo "$RV" --until 2099-01-31 --words yes; [ "$RC" = 1 ] && grep -q 'still open' "$T/out" || fail 'a second one was opened over it'; S pages --look-at "$T/look"; [ "$RC" = 1 ] || fail 'pages were made over an open round'
# stopped after each write: the fake gh's and git's own failures, then the same call again
rg=$(command -v git); mkdir "$T/stop"; printf '#!/bin/sh\ncase " $* " in *" push "*) n=$(($(cat "%s/n") - 1)); echo $n > "%s/n"; "%s" "$@"; r=$?; [ "$n" != 0 ] || exit 1; exit $r ;; esac\nexec "%s" "$@"\n' "$T" "$T" "$rg" "$rg" > "$T/stop/git"; chmod +x "$T/stop/git"
for n in 1 2; do rm -rf "$RF" .vid/tw/reviews; S pages --look-at "$T/look"; echo $n > "$T/n"; P0=$PATH; PATH="$T/stop:$PATH"; S open --repo "$RV" --until 2099-01-31 --words yes; PATH=$P0; [ "$RC" = 1 ] && [ ! -d "$RF/prs/1" ] || fail "stop $n did not stop it"
  S open --repo "$RV" --until 2099-01-31 --words yes; [ "$RC" = 0 ] && [ "$(g rev-list --count review/1)" = 2 ] && [ "$(g rev-list --count main)" = 1 ] && [ "$(ls "$RF/prs")" = 1 ] || fail "after stop $n: not one commit and one pull request"; done
sed '/^pr /d' .vid/tw/reviews/1/round > "$T/x"; cat "$T/x" > .vid/tw/reviews/1/round; S open --repo "$RV" --until 2099-01-31 --words yes; [ "$RC" = 0 ] && [ "$(ls "$RF/prs")" = 1 ] && [ "$(sed -n 's/^pr //p' .vid/tw/reviews/1/round)" = 1 ] || fail 'a pull request made and not recorded was made twice'
# the second round, in the same repository: only what is new
PRN=1; S answer 1; [ "$RC" = 0 ] || fail 'the first round did not end'; sed 's/one digest a day/two digests a day/' STAGES.md > "$T/x"; cat "$T/x" > STAGES.md; git commit -qam two
S pages --look-at "$T/look"; : > "$T/gh/writes"; S open --repo "$RV" --until 2099-02-28 --words yes; [ "$RC" = 0 ] && grep -qx "$RV push refs/heads/review/2" "$T/gh/writes" && ! grep -q 'repo create\|heads/main' "$T/gh/writes" || fail 'the second round was not opened in the same repository'
[ "$(g diff --name-only main review/2)" = stages.md ] && [ "$(g diff --numstat main review/2 | cut -f1,2 | tr '\t' ' ')" = '1 1' ] || fail 'the second round shows more than what is new'
echo 'review-open: ok'
