#!/bin/sh
# Purpose: selftest case — each ruled comment answered once, and the round ended (SPEC-ON-GITHUB part 2, R5). Every answer is S-11: its outcome's line, `to:` the
# comment, a blank line, the ruling's text with no path of this machine; a reply on a line, a comment on the whole and for a review, a comment on the issue, then
# closed. Two with the same outcome are both answered; one waits for its ruling, a change for its commit; a comment opened again gets a new answer with the same
# outcome; stopped after each post, a repeat gives none twice; one that comes late, as the pages go to main too, keeps the round open. When none is open the pages go to main, unforced, and
# the pull request ends; where GitHub does not end it, it is closed; after somebody pressed Merge, or moved main, nothing is pushed and the round ends. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN SPC 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT; export HOME="$T/home" VID_NET_WAIT=0; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "review-answer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/pages-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/spec-review.sh"
g() { git --git-dir="$RF/remote.git" "$@"; }; R1=.vid/tw/reviews/1
sr_project "$T/toy"; cp -R "$T/toy" "$T/toy0"
start() { cd "$T"; rm -rf "$T/toy" "$RF"; cp -R "$T/toy0" "$T/toy"; cd "$T/toy"; : > "$T/gh/writes"; sr_open; }
rl() { S rule 1 "$1" "$2" "$3" --words ok; [ "$RC" = 0 ] || fail "$1 $2 was refused"; }
five() { sr_line ana product.md:3 'one'; A=$ID; sr_line ana product.md:9 'two'; B=$ID; sr_whole bo 'three'; sr_said cy COMMENTED 'four'; V=$ID; sr_issue cy 'five' 'words'; I=$ID; S read
  rl line-$A spec 'REQ-001 says "one" \ a day'; rl line-$B spec "see $T/toy/PRD.md"; rl whole-1001 change 'a cap'; rl review-$V later 'after the pilot'; rl issue-$I team 'yours'; }
start; sr_line ana product.md:3 'one'; five; S answer 1; [ "$RC" = 3 ] && [ "$(sr_posts)" = 4 ] || fail 'not the four that are ready'
grep -q 'its change is not in the spec yet' "$T/out" && [ "$(tail -n 1 "$T/out")" = 'review 1: 2 open, 4 answered' ] && [ -z "$(sed -n 's/^ended //p' $R1/round)" ] || fail 'the two that wait are not told'
W1=$(ls "$RF/prs/1/threads/$A/comments" | tail -n 1); [ "$(cat "$RF/prs/1/threads/$A/comments/$W1")" = "vid: answered — the spec says it
to: https://github.com/$RV/pull/1#discussion_r$A

REQ-001 says \"one\" \\ a day" ] || { cat "$RF/prs/1/threads/$A/comments/$W1" > "$T/out"; fail "the reply is not S-11's"; }
grep -rq "$T/toy" "$RF/prs" && fail 'a path of this machine went out'
grep -lx 'vid: answered — not now' "$RF"/prs/1/comments/* > /dev/null && grep -lx 'vid: answered — your call' "$RF/issues/$I/comments"/* > /dev/null && [ "$(cat "$RF/issues/$I/state")" = CLOSED ] || fail "the review's or the issue's answer"
[ "$(grep -c 'heads/main$' "$T/gh/writes")" = 1 ] || fail 'main was pushed with items open'
S answer 1; [ "$RC" = 3 ] && [ "$(sr_posts)" = 4 ] || fail 'an item was answered twice'
O=$(sed -n '/ — on product.md:3 — /s/ .*//p' "$T/out"); rl "$O" later 'later'; echo cap >> PRD.md; git commit -qam cap; S in 1 whole-1001 HEAD; sr_more $A bo 'again'; S answer 1; [ "$RC" = 3 ] && [ "$(sr_posts)" = 6 ] || fail 'one opened again kept its old answer, or the change was not told'
rl line-$A spec 'REQ-001, as said'; S answer 1; [ "$RC" = 0 ] && [ "$(sr_posts)" = 7 ] && grep -rqx "to: https://github.com/$RV/pull/1#discussion_r$ID" "$RF/prs/1/threads/$A" || fail 'the same outcome was not said again to the newer comment'
[ "$(g rev-parse main)" = "$(g rev-parse review/1)" ] && [ "$(cat "$RF/prs/1/state")" = MERGED ] && grep -q '^ended pushed ' $R1/round && ! grep -q 'pr close' "$T/gh/writes" || fail 'the round did not end by the push'
N=$(wc -l < "$T/gh/writes"); S answer 1; [ "$RC" = 0 ] && [ "$(wc -l < "$T/gh/writes")" = "$N" ] || fail 'an ended round wrote again'
# stopped after each post: gh dies after its k-th write, and the same call again
FG=$(command -v gh); mkdir "$T/stop"; cat > "$T/stop/gh" <<SH
#!/bin/sh
case "\$1 \$2 \$3" in 'pr comment '*|'issue comment '*|'issue close '*|'api -X POST') n=\$((\$(cat "$T/n") - 1)); echo \$n > "$T/n"; "$FG" "\$@"; r=\$?; [ \$n != 0 ] || { echo 'gh: connection reset' >&2; exit 1; }; exit \$r ;; esac
exec "$FG" "\$@"
SH
chmod +x "$T/stop/gh"
start; five; echo cap >> PRD.md; git commit -qam cap; S in 1 whole-1001 HEAD; cp -R "$T/toy" "$T/k.toy"; cp -R "$RF" "$T/k.rf"
for n in 1 2 3 4 5 6; do cd "$T"; rm -rf "$T/toy" "$RF"; cp -R "$T/k.toy" "$T/toy"; cp -R "$T/k.rf" "$RF"; cd "$T/toy"; echo $n > "$T/n"; P0=$PATH; PATH="$T/stop:$PATH"; S answer 1; PATH=$P0; [ "$RC" = 1 ] || fail "stop $n did not stop it"
  S answer 1; [ "$RC" = 0 ] && [ "$(sr_posts)" = 5 ] && [ "$(cat "$RF/issues/$I/state")" = CLOSED ] && [ "$(cat "$RF/prs/1/state")" = MERGED ] || fail "after stop $n: $(sr_posts) answers"; done
# GitHub does not end the pull request; Merge pressed by a reviewer, whose commit is then main; main moved another way
start; : > "$T/gh/no-land"; S answer 1; [ "$RC" = 0 ] && [ "$(cat "$RF/prs/1/state")" = CLOSED ] && grep -q '^ended pushed ' $R1/round || fail 'one GitHub did not end was not closed'; rm "$T/gh/no-land"
for how in merged moved; do start; M=$(git --git-dir="$RF/remote.git" -c user.name=ana -c user.email=ana@example.invalid commit-tree "$(g rev-parse 'review/1^{tree}')" -p "$(g rev-parse main)" $([ $how = moved ] || echo -p "$(g rev-parse review/1)") -m "$how"); g update-ref refs/heads/main "$M"
  sr_whole ana 'and this'; S read; [ "$RC" = 0 ] || fail "$how: unread"; rl whole-1001 later 'later'; S answer 1; [ "$RC" = 0 ] && [ "$(sr_posts)" = 1 ] && [ "$(g rev-parse main)" = "$M" ] && grep -q '^ended moved ' $R1/round && [ "$(cat "$RF/prs/1/state")" != OPEN ] || fail "$how: main was pushed, or the round did not end"
  echo "- **Out:** $how" >> STAGES.md; git commit -qam out; S pages --look-at "$T/look"; S open --repo "$RV" --until 2099-02-28 --words yes; [ "$RC" = 0 ] && [ "$(g rev-parse 'review/2^')" = "$M" ] && [ "$(g diff --name-only main review/2)" = stages.md ] || fail "$how: the next round does not start from main as it stands"; done
# a comment that comes between the last read and the push keeps the round open, and a repeat ends it
start; sr_line ana product.md:3 'one'; A=$ID; S read; rl line-$A later 'later'
printf '#!/bin/sh\nmkdir -p "%s"; cd "%s" || exit 0; [ -e 950 ] || { echo late > 950; echo bo > ../cby/950; }\n' "$RF/prs/1/threads/$A/comments" "$RF/prs/1/threads/$A/comments" > "$RF/remote.git/hooks/post-receive"; chmod +x "$RF/remote.git/hooks/post-receive"
S answer 1; [ "$RC" = 3 ] && grep -q 'the round stays open for it' "$T/out" && [ -z "$(sed -n 's/^ended //p' $R1/round)" ] || fail 'the round ended with a late comment open'; S pages --look-at "$T/look"; [ "$RC" = 1 ] || fail 'a new round over it'
rl line-$A later 'later too'; S answer 1; [ "$RC" = 0 ] && [ "$(sr_posts)" = 2 ] && grep -q '^ended pushed ' $R1/round || fail 'the late comment was not answered, or the round not ended'
# the pages kept here changed: nothing is pushed
start; echo more >> $R1/pages/product.md; M=$(g rev-parse main); S answer 1; [ "$RC" = 1 ] && [ "$(g rev-parse main)" = "$M" ] || fail 'pages nobody reviewed went to main'
echo 'review-answer: ok'
