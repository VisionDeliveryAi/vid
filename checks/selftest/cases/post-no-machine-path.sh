#!/bin/sh
# Purpose: selftest case — no path of the machine ViD runs on reaches a ticket or a comment, in both GitHub modes (TDL-12; lib.sh MPF).
# First the rule alone: a path under the home folder, a folder name with a space in it too, the project's folder, an outside disk, a
# `~/` path in a comment; and what stays: a product's own address, a file of the project named by its short path, a longer folder name.
# Then an amendment whose cause is the owner's sentence with such a path in it: its notice keeps the sentence and says "(a path on our
# machine)" for the path, in GitHub auto (the plan change's words) and in GitHub manual (--cause), and so does a withdrawal's in
# manual; no issue, body or comment holds the path, and ViD's own record of the change keeps it. Env: CHECKS.
# selftest-limit: 900 s — two toys
# selftest-reads: none
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; T=$T0/a; mkdir -p "$T"; : > "$T/out"
fail() { echo "post-no-machine-path: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
X='(a path on our machine)'; PH="$HOME/Library/My Designs/screens v2/index.html"
# the rule, the home folder one that no temporary folder holds (US, HM: no path of a machine stands in a shipped file, release-set)
US=Users; HM=home; HR=/$HM/ann; PR="$HR/Library/My Designs/screens v2/index.html"
cat > "$T/in" <<EOF2
the sign-in follows $PR, as drawn.
"$PWD/PRD.md" and /Volumes/Disk/a.md
see ~/Work/x
GET /$US/12 and /$HM, src/a.js, ${HR}x/a
EOF2
printf '%s\n' "the sign-in follows $X, as drawn." "\"$X\" and $X" "see $X" "GET /$US/12 and /$HM, src/a.js, ${HR}x/a" > "$T/want"
( . "$CHECKS/lib.sh"; HOME=$HR; export HOME; awk "$MPF"' { print unpath($0, 1) }' "$T/in" ) > "$T/out" 2>&1; cmp -s "$T/out" "$T/want" || fail 'the rule does not write the paths as it should'
clean() { ! grep -rqF -e "$HOME" -e "$PWD" "$T/gh/issues" || { grep -rF -e "$HOME" -e "$PWD" "$T/gh/issues" > "$T/out"; fail "$1: a path of this machine is on GitHub"; }; }
said() { cp "$T/am" "$T/out"; grep -qF "$1" "$T/am" || fail "$2"; clean "$2"; }
WY="the sign-in follows $PH, the owner says"; WS="the sign-in follows $X, the owner says"
# GitHub auto: the plan change's words
tw_toy "$T/toy"; FAKEGH=$T/gh; tw_skel || { cp "$T/sk" "$T/out"; fail 'the skeleton round failed'; }
tw_start S02 && tw_post step S02 || { cat "$T/werr" "$T/post" > "$T/out"; fail "S02's ticket failed"; }; N=$TW_N
am_move ROW-012 S02 S04; am_change "$N" "$WY" || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1; sh "$CHECKS/github.sh" tw-sync >> "$T/out" 2>&1
tw_post amend "$N" || { cat "$T/werr" "$T/post" > "$T/out"; fail "#$N was not amended in auto"; }
am_comment "$N" 'vid: amended' > "$T/am"; said "$WS" 'the notice in GitHub auto does not keep the cause without its path'
grep -qF "$PH" .vid/metrics-events || fail "ViD's own record of the change lost the path"
# GitHub manual: the move's cause, and a withdrawal's
cd "$T0"; T=$T0/m; mkdir -p "$T"; : > "$T/out"; fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; N=$FM_N
am_move DIF-001 S04 S03; am_change "$N" "$WY" || { cp "$T/chg" "$T/out"; fail 'the plan change was refused'; }
am_amend "$N" "Yes, amend #$N" "$WY" || { cp "$T/post" "$T/out"; fail "#$N was not amended in manual"; }
am_comment "$N" 'vid: amended' > "$T/am"; said "$WS" 'the notice in GitHub manual does not keep the cause without its path'
fm_post S05 || { cp "$T/post" "$T/out"; fail 'S05 was not posted in manual'; }; N=$FM_N
grep -v '^step S05 \|^needs ROW-017 ' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md; pt_rs 's/ | fakes: S05//'
printf 'ROW-017\tno-step\t2026-11-19T11:00:00Z\tsearch waits, the owner says\n' > .vid/tw/to-place
am_change "$N" 'S05 waits' || { cp "$T/chg" "$T/out"; fail 'the plan change for S05 was refused'; }
sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1; sh "$CHECKS/github.sh" tw-sync >> "$T/out" 2>&1
sh "$CHECKS/github.sh" tw-close --words "Yes, withdraw #$N" --cause "$WY" "$N" > "$T/out" 2>&1 || fail "#$N was not withdrawn in manual"
am_comment "$N" 'vid: withdrawn' > "$T/am"; said "$WS" 'the withdrawal does not keep the cause without its path'
echo 'post-no-machine-path: ok'
