#!/bin/sh
# Purpose: selftest case — the words of a change (SPEC-ON-GITHUB part 2, R10 to R14). Each text of checks/change.sh that opens like a message is one of S-4 to S-8, S-13, or S-12, which it reads, and each of those is
# there; its header names every state of the log and every line the calls print. What the other change-* cases post is held to contract/spec there, by the
# one check of the contract (the fixture's ch_posts). Env: CHECKS.
# selftest-reads: the files checks/change.sh — its words and its header
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); T0=$T; trap 'rm -rf "$T0"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-text: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
F=$CHECKS/change.sh; : > "$T/err"; grep -v '^#' "$F" | grep -oE 'vid: [a-z]+' | sort -u > "$T/out"; printf 'vid: answer\nvid: back\nvid: change\nvid: in\nvid: no\nvid: wanted\nvid: yes\n' | cmp -s - "$T/out" || fail 'a message that is none of S-4 to S-8, S-12 or S-13, or one missing'
sed -n '1,/^set -u/p' "$F" > "$T/hd"; for k in seen checked review asked yes landed in back no gone; do grep '^#' "$T/hd" | grep -q "[ \`]$k\b" || fail "the header does not name the state $k"; done
grep -v '^#' "$F" | grep -oE 'echo "(change-[a-z]+|asked|changes unread)' | sed 's/^echo "//' | sort -u > "$T/out"; while IFS= read -r l; do grep -q "\`$l " "$T/hd" || fail "the header does not name the line $l"; done < "$T/out"; for l in due review yes place back in gone other; do grep -qx "change-$l" "$T/out" || fail "no line change-$l"; done
