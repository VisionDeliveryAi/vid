#!/bin/sh
# Purpose: selftest case — dm.sh next judges the reason a setup pass wrote for keeping test files one after another (AUTO-START R1; devagent/dev-manager/dm.sh). A reason in the form of an older
# version is due once. With `needs <file>` left by a pass, that file unchanged at main: off, no line. The file changed at main: a setup line, before the next run. Changed while the pass worked: due
# again. A missing line: nothing before the product runs on GitHub, the skeleton's own head report there or not, then due; `split: none — needs …` with no together: is judged by itself. When main cannot be fetched, the last state stands.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; fail() { echo "speed-reason-file: $*" >&2; cat "$T/out" "$T/err" "$W"/speed* >&2 2>/dev/null || true; exit 1; }
. "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/speed-lib.sh"
sp_work; F='side by side'; rec 'split: files' 'together: none — cfg.txt'; st() { awk -F'\t' -v f="$F" '$1 == f { print $2 }' "$W/speed"; }
is "setup $F — the record says together: none — cfg.txt"; grep -qx none "$T/all" && fail 'none beside a setup line' || :
# a pass that names the file in the form: its job note holds the line and main's commit; then nothing, the file as it was
pass - 'the record says what it needs' 'split: files' 'together: none — needs cfg.txt'; grep -qxF "setup $F — the record says together: none — cfg.txt" "$W/agents/$PA/note" && grep -qF "$(git -C "$T/s" rev-parse HEAD)" "$W/agents/$PA/note" || fail 'the job note has not the line, or not the commit'
is ''; is ''; [ "$(st)" = off ] || fail 'not off'; echo x > "$T/s/other"; git -C "$T/s" add other; sg -C "$T/s" commit -qm other; git -C "$T/s" push -q origin main; is ''
main_ two; is "setup $F (try 2 of 3) — cfg.txt changed again after the last try"
# main unreachable: the last state stands, due here
mv "$T/code.git" "$T/away"; git -C "$W/clones/dm" update-ref -d refs/remotes/origin/main; sh "$DM" next > "$T/all" 2>/dev/null || true; grep -q "^setup $F (try 2 of 3)" "$T/all" || fail 'main unreachable: the due line went'; mv "$T/away" "$T/code.git"
# the file changes while the pass works
begin; main_ three; echo done > "$W/agents/$PA/handback"; sh "$DM" 'done' "$PA" 5 > /dev/null 2>&1; is "setup $F (try 3 of 3) — cfg.txt changed again after the last try"
# a missing line, before and after a head report
rm -f "$W"/speed*; rm -rf "$W/agents"; rec; is ''; rec 'split: files'; is ''; rec 'split: none — needs cfg.txt'; is "setup $F — its reason was not looked at yet: needs cfg.txt"
head_ 1; rec; is ''; rec 'split: files'; is ''   # the skeleton's own report, made before there was a product
head_; rec; is "setup $F — the record has no split: line"; rec 'split: files' 'together:'; is "setup $F — the record has no together: line"
rec 'split: files' 'together: 3' 'shares: x'; is ''; rec 'split: files' 'together: none — its own tool runs 4'; is ''; rec 'split: files' 'together: 1'; is "setup $F — the record says together: 1"
echo 'speed-reason-file: ok'
