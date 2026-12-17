#!/bin/sh
# Purpose: selftest case — the proposal goes stale only on what can change it (BL-B1 R3, F-51). On the form fixture's toy
# (fixtures/form.sh), S02 posted as #N2 and S03 as #N3; ROW-021 added and committed (pending); the analysis of a candidate putting it
# in a new step S06 writes .vid/next/proposal/hash-parts, `<part> TAB <12 hex>` a line, HEAD and the files read at HEAD among them.
# The team rewords #N2's description, and then adds a sub-issue under it: `replan.sh ready` still lists `apply analysis` (fresh).
# #N2's description then names a test it did not (ROW-017): stale, `ticket #N2's tests changed` named, and "this may change the
# proposal". Back as it was, fresh again; #N3 closed: stale, `#N3 closed` named. Back open, fresh; then a commit that touches no file
# the proposal reads: still fresh (P9-5), `replan.sh fresh` and the page say so; a spec file committed: stale, the files read at HEAD named,
# `fresh` saying `stale`, and the apply refused, exit 4; that file as it was: fresh, and the apply goes on at once, the applied commit HEAD, the
# proposal's target and its HEAD part HEAD's. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-hash-parts: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; N3=$FM_N
awk '{ print } /^ROW-020 / && !d { print "ROW-021 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"; d = 1 }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-021 landed'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
blk() { awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md; }
C=$T/cand; mkdir -p "$C"
blk | sed -e '/^step S05 /{p;s/.*/step S06 | name: the day of the last digest | modules: digest | builds-on: S02 | rows: ROW-021 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-021 | -/;}' > "$C/block"
printf 'S06\tscope-change\tcommit:%s\tROW-021 is built and tested in a step of its own\n' "$(git rev-parse --short HEAD)" > "$C/changes"
printf 'trigger\tnot-taken #%s\tthe team takes it in its own time; no plan change helps it\ntrigger\tnot-taken #%s\tthe team takes it in its own time; no plan change helps it\n' "$N2" "$N3" > "$C/left"
printf 'none\n' > "$C/review"; pt_placed "$C/placement"
sh "$CHECKS/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail 'the analysis was refused'
P=.vid/next/proposal
[ -s "$P/hash-parts" ] && ! grep -qv "^[^${TB}]*${TB}[0-9a-f]\{12\}\$" "$P/hash-parts" || { cp "$P/hash-parts" "$T/out" 2>/dev/null || :; fail 'the proposal keeps no hash-parts of `<part> TAB <12 hex>` lines'; }
grep -q "^HEAD${TB}" "$P/hash-parts" && grep -q "^files at HEAD${TB}" "$P/hash-parts" || { cp "$P/hash-parts" "$T/out"; fail 'hash-parts holds no HEAD or files-at-HEAD part'; }
# ready <what>: replan.sh ready into $T/rd
ready() { sh "$CHECKS/replan.sh" ready > "$T/rd" 2>&1 || { cp "$T/rd" "$T/out"; fail "replan.sh ready failed ($1)"; }; cp "$T/rd" "$T/out"; }
fresh() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; ready "$1"; grep -q "^apply${TB}analysis${TB}" "$T/rd" || fail "the proposal is not fresh after $1"; }
stale() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; ready "$1"; grep -q "^apply${TB}analyse${TB}.*$2" "$T/rd" || fail "the proposal is not stale after $1, naming: $2"; }
fresh 'the analysis'
cp "$FAKEGH/issues/$N2/body" "$T/b2"
printf "\nThe team's own note: the feed is read at six.\n" >> "$FAKEGH/issues/$N2/body"
fresh 'a reworded description'
SUB=$(gh_issue 'Split out: the feed reader'); gh_sub "$SUB" "$N2"
fresh 'a sub-issue added'
printf -- '- ROW-017, ours too\n' >> "$FAKEGH/issues/$N2/body"
stale 'a body naming a new test' "ticket #$N2's tests changed.*this may change the proposal"
cp "$T/b2" "$FAKEGH/issues/$N2/body"; fresh 'the body as it was'
echo CLOSED > "$FAKEGH/issues/$N3/state"
stale "#$N3 closed" "#$N3 closed.*this may change the proposal"
echo OPEN > "$FAKEGH/issues/$N3/state"; fresh "#$N3 open again"
printf 'a note of the owner\n' > NOTES.txt; g add NOTES.txt; g commit -qm 'a note outside the spec'
fresh 'a commit of a file the proposal does not read'
fr() { RC=0; sh "$CHECKS/replan.sh" fresh > "$T/out" 2>&1 || RC=$?; }
fr; [ "$RC" = 0 ] && grep -qx fresh "$T/out" || fail "replan.sh fresh, HEAD moved by another file, exited $RC"
sh "$CHECKS/replan.sh" page > "$T/out" 2>&1 || fail 'the page was refused, HEAD moved by another file'
cp DECISIONS.md "$T/dec"; printf '\nA line of the spec.\n' >> DECISIONS.md; g commit -qam 'a spec file'
stale 'a spec file committed' 'HEAD moved.*the files the proposal reads at HEAD changed; this may change the proposal\|the files the proposal reads at HEAD changed.*this may change the proposal'
fr; [ "$RC" = 1 ] && grep -qx stale "$T/out" || fail "replan.sh fresh, a spec file changed, exited $RC"
A0=$(cat .vid/tw/applied); RC=0; sh "$CHECKS/replan.sh" apply --words 'Yes, apply it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 4 ] && grep -q 'the files the proposal reads at HEAD changed' "$T/out" && [ "$(cat .vid/tw/applied)" = "$A0" ] || fail "the apply over a changed spec file exited $RC, or does not name it"
cat "$T/dec" > DECISIONS.md; g commit -qam 'the spec file as it was'; H=$(git rev-parse HEAD); fresh 'the spec file as it was'
RC=0; sh "$CHECKS/replan.sh" apply --words 'Yes, apply it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && [ "$(cat .vid/tw/applied)" = "$H" ] || fail "the yes, HEAD moved by files the proposal does not read, was not applied at once (exit $RC)"
D=.vid/next/applied-proposal; [ "$(cat $D/target)" = "$H" ] && [ "$(sed -n "s/^HEAD$TB//p" $D/hash-parts)" = "$(printf '%s\n' "$H" | git hash-object --stdin | cut -c1-12)" ] || { cat $D/target $D/hash-parts > "$T/out"; fail "the applied proposal's target or HEAD part is not HEAD's"; }
exit 0
