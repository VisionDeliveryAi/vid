#!/bin/sh
# Purpose: selftest case — the yes said on the pull request (SPEC-ON-GITHUB part 2, R13, S-5). It counts, and no question is asked, only from the login in charge, never edited, for the head
# as it is and with the count the change's text says; before the check and after the question alike. From another login, in an edited comment, for another head,
# with another count, with a new decision that names something the change touches, or after a fresh review, the question is asked. No change lands on it by itself. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-yes: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
W='/vid fix: seen: the old words ; right: at once ; stays: the rest'
ch_project auto; H=$(dirname "$HOMR"); ch_open "$T/w" ben; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft "$W"; CH hand-in $DN; [ "$RC" = 0 ] || fail 'not handed in'; HD=$(ch_head 1); ch_p; cp "$H/prs/1/body" "$T/b0"; N0=$(git rev-parse HEAD)
# <what> <the check's word>: the change read and checked anew
t() { rm -rf .vid/tw/changes; CH read; CH check 1; [ "$RC" = 0 ] && [ "$(cut -d' ' -f1,2 "$T/out")" = "$2 1" ] || fail "$1: $(cat "$T/out") (exit $RC)"; rm -f "$H/prs/1/comments/"* "$H/prs/1/ced/"* 2>/dev/null || :; }
Y="vid: yes $HD — yes, take it"; ch_say 1 toy "$Y"; t 'the person in charge' change-yes; CH read; [ "$(cat "$T/out")" = 'change-yes 1' ] && grep -q '^yes #1 .* by=toy words="yes, take it"$' .vid/tw/changes/log || fail 'the yes is not named until it lands'
ch_say 1 ben "$Y"; t 'another login' asked; ch_say 1 toy "$Y"; echo 2026-12-01T00:00:00Z > "$H/prs/1/ced/$_k"; t 'an edited comment' asked; ch_say 1 toy "vid: yes 1111111111111111111111111111111111111111 — yes"; t 'another head' asked; ch_say 1 toy "I say: $Y"; t 'words that only hold it' asked
sed 's/^count: 1 changed/count: 0 changed/' "$T/b0" > "$H/prs/1/body"; ch_say 1 toy "$Y"; t 'another count' asked; cp "$T/b0" "$H/prs/1/body"
ch_say 1 toy "$Y"; echo 2099-01-01T00:00:00Z > "$H/prs/1/edited"; t 'a text edited after the yes' asked; : > "$H/prs/1/edited"
# after the question: the next read takes it, without a second question
t 'nothing said' asked; CH read; [ ! -s "$T/out" ] || fail 'named with nothing said'; ch_say 1 ben "$Y"; CH read; [ ! -s "$T/out" ] || fail 'another login after the question'; ch_say 1 toy "$Y"; CH read; [ "$(cat "$T/out")" = 'change-yes 1' ] || fail 'a yes after the question is not taken'
printf -- '- **D-802** the page of ROW-007 | why: y | enforced: ticket 4 | scope: project | origin: dev-side\n' >> DECISIONS.md; ch_quick 'the dev side'"'"'s'; ch_say 1 toy "$Y"; t 'a new decision about it' asked; ch_say 1 toy "$Y"; CH read; [ ! -s "$T/out" ] || fail 'a yes given before that decision was shown is taken'
echo '- **D-804** more | why: z | enforced: own' >> DECISIONS.md; ch_quick 'more'; ch_say 1 toy "$Y"; t 'other text since' change-review; ch_say 1 toy "$Y"; CH read; CH reviewed 1 "$T/rv"; [ "$(cat "$T/out")" = 'asked 1' ] || fail 'after a fresh review the question is not asked'
[ -z "$(git log --grep='^Change: ' --format=%H)" ] && [ "$(git rev-list --count "$N0..HEAD")" = 2 ] || fail 'a change landed by itself'
ch_posts
