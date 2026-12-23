#!/bin/sh
# Purpose: selftest case — the notice on a replaced ticket part names the writing as a team's tool looks for it (SP-F74): the newest
# comment opening `vid: replaced`, searched for `writing ([0-9a-f]+)`, gives the writing the ticket's parts now open with, on a line of
# its own with nothing beside it. Held in both forms of the notice and both GitHub modes, on the form fixture's toy with decisions
# enough for parts: S02 posted and amended in GitHub auto with no issue form (part 1 the body); S03 posted in the form and amended in
# GitHub manual, then amended in GitHub auto (every part a comment). A notice already posted in the old words stays as it is while its
# ticket is not amended, is no part of the writing github.sh ticket-writing joins, and names the current writing once its ticket is
# amended. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T"
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replaced-notice-search: $*" >&2; cat "$T/werr" "$T/post" "$T/chg" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'; I=$FAKEGH/issues
mode() { printf 'setup-answered key=github-mode value="%s" words="%s, for the toy" at=2026-11-19T09:%s:00Z\n' "$1" "$1" "$2" >> .vid/plan/setup; }
# current <n>: the writing part 2 of the ticket now opens with, the newest of its part comments
current() { for k in $(ls "$I/$1/comments" | sort -n); do head -n 1 "$I/$1/comments/$k"; done | sed -n "s/^Ticket #$1, part 2 of [0-9]*, writing \([0-9a-f]*\)\.\$/\1/p" | tail -n 1; }
# search <n> <which>: the team's tool's own search, and the line it stands on
search() { c=$(am_comment "$1" 'vid: replaced'); [ -n "$c" ] || fail "$2: #$1 has no comment opening vid: replaced"; w=$(current "$1"); [ -n "$w" ] || fail "$2: #$1 has no current part 2"
  g=$(printf '%s\n' "$c" | grep -oE 'writing [0-9a-f]+' | sed 's/^writing //' | head -n 1) || :
  [ "$g" = "$w" ] || fail "$2: the search finds '${g:-nothing}', not the current writing $w, in: $c"
  printf '%s\n' "$c" | grep -qx "writing $w" || fail "$2: the writing does not stand on a line of its own: $c"
  printf '%s\n' "$c" | grep -q "issuecomment-" || fail "$2: the notice names no current part comment: $c"; }
old() { printf 'vid: replaced. This comment held a part of an earlier writing of this ticket. The current writing, %s, is this issue'"'"'s body, then its part comments https://github.com/owner/code/issues/%s#issuecomment-1.\n' "$(current "$1")" "$1"; }
one() { for k in $(ls "$I/$1/comments" | sort -n); do head -n 1 "$I/$1/comments/$k" | grep -q '^vid: replaced\.' && { echo "$k"; return; }; done; }
# GitHub auto, no issue form: part 1 the body
mode auto 10; grep '^issue-form:' .vid/tw/settings > "$T/fk"; grep -v '^issue-form:' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
awk 'BEGIN { for (i = 1; i <= 700; i++) printf "- **D-%d** every page keeps one plain wording for the same thing, so readers learn it once and trust it after that | why: a large decision set | enforced: convention\n", 100 + i }' >> DECISIONS.md; g commit -qam 'decisions enough for parts'
tw_ratify 'Yes, publish it' || fail 'the plan could not be ratified in auto'
fm_prep S02 && sh "$CHECKS/github.sh" tw-post "$FM_F" > "$T/post" 2>&1 || fail 'S02 was not posted in auto'
N2=$(awk '$1 == "published" && / step=S02 / { print $2 }' .vid/tw/log); [ -n "$(current "$N2")" ] || fail "#$N2 went out in one part, so the case shows nothing"
am_move ROW-002 S04 S02; am_change "$N2" 'S02 takes a row of S04' || fail 'the plan change was refused'
tw_post amend "$N2" || fail "#$N2 was not amended in auto"; search "$N2" 'GitHub auto, part 1 the body'
K2=$(one "$N2"); old "$N2" > "$I/$N2/comments/$K2"; cp "$I/$N2/comments/$K2" "$T/old2"
# GitHub manual, the form: every part a comment
mode manual 20; cat "$T/fk" >> .vid/tw/settings; git rev-parse HEAD > .vid/tw/applied
fm_post S03 || fail 'S03 was not posted in manual'; N3=$FM_N
am_move ROW-011 S04 S03; am_change "$N3" 'S03 takes a row of S04' || fail 'the second plan change was refused'
am_amend "$N3" "Yes, amend #$N3" || fail "#$N3 was not amended in manual"; search "$N3" 'GitHub manual, every part a comment'
# a notice in the old words: no part of the writing that stands, kept while its ticket is not amended, brought to the current writing by
# its ticket's amendment; that one in GitHub auto, every part a comment
K3=$(one "$N3"); old "$N3" > "$I/$N3/comments/$K3"
sh "$CHECKS/github.sh" ticket-writing "$N3" "$T/j" > "$T/tw" 2>&1 && grep -q "^writing $N3 $(current "$N3") comments " "$T/tw" || { cp "$T/tw" "$T/post"; fail 'the writing that stands is not read beside an old notice'; }
mode auto 30; tw_ratify 'Yes, in auto again' || fail 'the plan could not be ratified in auto again'
am_move ROW-018 S04 S03; am_change "$N3" 'S03 takes ROW-018' || fail 'the third plan change was refused'
sh "$CHECKS/github.sh" spec-export > "$T/post" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/post" 2>&1 || fail "the export was refused"
tw_post amend "$N3" || fail "#$N3 was not amended in auto"; search "$N3" 'GitHub auto, every part a comment'
printf '%s\n' "$(cat "$I/$N3/comments/$K3")" | grep -qx "writing $(current "$N3")" || fail "#$N3's notice in the old words was not brought to the current writing: $(cat "$I/$N3/comments/$K3")"
cmp -s "$T/old2" "$I/$N2/comments/$K2" || fail "#$N2's notice in the old words was rewritten, though #$N2 was not amended"
echo 'replaced-notice-search: ok'
exit 0
