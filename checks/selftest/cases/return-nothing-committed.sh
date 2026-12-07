#!/bin/sh
# Purpose: selftest case — what a builder that committed nothing hands back (BL-B6 §2, B-19). The brief-write
# fixture with bw_builder and bw_return (brief 1-builder-1). The builder's branch vid/1-builder-1 is a worktree at the
# brief's base with nothing committed and an uncommitted file, saved with `save`. Convicts unless a return naming
# `commit: <that head>` (the base), every row `not`, is accepted with `--agent a1`, says 0 of 2 rows pass and prints
# the continuation package of its try. Then, in the plugin repository (skills/ beside checks/, else exit 77),
# vid-build's hand-back says `commit:` is always the branch's head as it stands, the base when nothing was
# committed, never `none`, and that work it could not commit is saved and handed back with its rows `not`.
# Env: CHECKS.
# selftest-reads: the files skills/vid-build/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'git -C "$T/repo" worktree remove --force "$T/wt" >/dev/null 2>&1 || true; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/brief-write.sh"
fail() { echo "return-nothing-committed: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
bw_plugin; bw_repo "$T/repo"; bw_builder; bw_return || fail 'the fixture brief was refused'
B=$(bw_out); grep -qx 'try: 1-builder-1' "$B" || fail 'the fixture brief is not 1-builder-1'
Q=$(sed -n 's/^quoted-at:[[:space:]]*\([0-9a-f]*\).*/\1/p' "$B" | head -n 1); [ -n "$Q" ] || fail 'the brief has no quoted-at'
WT=$T/wt; g worktree add -q -b vid/1-builder-1 "$WT" "$Q"
mkdir -p "$WT/app"; printf 'refused at commit\n' > "$WT/app/wip.txt"
sh checks/brief.sh save "$B" --worktree "$WT" > "$T/out" 2>&1 || fail 'save was refused'
H=$(git -C "$WT" rev-parse HEAD); [ "$H" = "$(git rev-parse "$Q^{commit}")" ] || fail 'the branch is not at its base'
printf 'brief: %s\nbranch: vid/1-builder-1\ncommit: %s\nROW-101 | not | none | a court refused the commit; the work is saved\nROW-102 | not | none | a court refused the commit; the work is saved\n' "$B" "$H" > .vid/briefs/1/builder-1.return.md
sh checks/brief.sh return .vid/briefs/1/builder-1.return.md --agent a1 > "$T/out" 2>&1 || fail 'the return of the base, every row not, was refused'
grep -qF '(0 of 2 rows pass)' "$T/out" || fail 'the return does not say 0 of 2 rows pass'
grep -qx 'continuation package: .vid/continuations/S1/1-builder-1' "$T/out" || fail 'the package is not printed'
SK="$CHECKS/../skills/vid-build/SKILL.md"
[ -f "$SK" ] || exit 77
F=$(awk '/^## The hand-back/ { on = 1; next } on && /^## / { exit } on' "$SK" | tr '\n' ' ' | tr -s ' ')
case "$F" in *'`commit:` is always your branch'"'"'s head as it stands when you hand back, whatever you committed: your base when you committed nothing, never `none`'*) ;; *) fail 'vid-build'"'"'s hand-back does not say commit: is the head, the base when nothing was committed, never none' ;; esac
case "$F" in *'Work you could not commit is saved this way and handed back with its rows `not`.'*) ;; *) fail 'vid-build'"'"'s hand-back does not say uncommitted work is saved and its rows handed back not' ;; esac
exit 0
