#!/bin/sh
# Purpose: selftest case — a re-plan's marks, the parts whose way of building is written nowhere (the vid-tech-design skill's look in
# GitHub manual). On the form fixture's toy, S02 posted, ROW-012 reworded and ROW-021 landed; the candidate puts ROW-021 in a new step S06.
# With no .vid/next/designs the page says nothing of a design reader. With one, the page's reviewers' paragraph gives, in one line after
# the two reviews, how many the reader found, each mark's step by its name, its promise and its reach, the owner's own ask in their words,
# that nothing waits, the command, and what was left with why; a file that holds the owner's asks alone (`steps=0`) names no reader; a warning of a mark not settled is a heads-up with a label of its own; a
# review shown again keeps it all. The analysis records none of it. The apply hands the file to `plan.sh designs read` once, after the plan is
# recorded and before its first post; refused, it says so with the reason and the command, keeps the file, and goes on to its posts and its end.
# The apply's own proposal shows the marks on its page too, records none when made, and its apply records them and takes the file away.
# plan.sh's `designs` is a stand-in in a scratch copy of checks/, every other call the real one. Env: CHECKS.
# selftest-limit: 1200 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "design-replan: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
# the stand-in: a `designs` call kept with its file, the newest recorded plan and the posts made by then; refused with $DS_REFUSE
cp -R "$CHECKS" "$T/ck"; cp "$CHECKS/plan.sh" "$T/plan.real"
{ sed -n 1p "$T/plan.real"; cat <<'SH'
if [ "${1:-} ${2:-}" = 'designs read' ]; then
  { echo "$*"; sed 's/^/  /' "$3"; echo "plan $(grep '^plan-change ' .vid/metrics-events | tail -n 1 | sed -n 's/.* hash=\([0-9a-f]*\) .*/\1/p')"; echo "posts $(grep -c '^amended ' .vid/tw/log)"; } >> "$DS_LOG"
  if [ -n "${DS_REFUSE:-}" ]; then sed 's/^design S06 /design S09 /' "$3" > "$3.x"; set -- designs read "$3.x"; trap 'rm -f "$3"' EXIT; fi; fi
SH
  sed 1d "$T/plan.real"; } > "$T/ck/plan.sh"
DS_LOG=$T/ds.log; export DS_LOG; : > "$DS_LOG"
RP=$T/ck/replan.sh; D=.vid/next/designs; P=.vid/next/proposal
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md |
  awk '{ print } /^ROW-020 / && !d { print "ROW-021 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"; d = 1 }' > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-012 reworded, ROW-021 landed'; am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
C=.vid/next/candidate; mkdir -p "$C"; printf 'none\n' > "$C/review"
awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md |
  sed -e '/^step S05 /{p;s/.*/step S06 | name: the day of the last digest | modules: digest | builds-on: S02 | rows: ROW-021 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-021 | -/;}' > "$C/block"
printf 'S06\tscope-change\tcommit:%s\tROW-021 is built and tested in a step of its own\n' "$(git rev-parse --short HEAD)" > "$C/changes"; pt_placed "$C/placement"
nm() { sed -n "s/^step $1 | name: \([^|]*[^ |]\) *|.*/\1/p" "$C/block"; }
said() { awk '/^## What the reviewers said$/ { on = 1; next } on && /^## / { exit } on && NF' "$P/REPLAN-PAGE.md" > "$T/said"; cp "$T/said" "$T/out"; [ "$(grep -c . "$T/said")" = 1 ] || fail "$1: the reviewers' paragraph is not one line"; }
# has <what is missing> <words>
has() { grep -qF -- "$2" "$T/said" || fail "the page does not give $1: $2"; }
# no look: nothing said
sh "$RP" analyse > "$T/out" 2>&1 || fail 'the analysis with no look was refused'
said 'no look'; ! grep -qi 'written nowhere\|vid-tech-design' "$T/said" || fail 'a page with no look speaks of one'; cp "$T/said" "$T/said0"
# the look's lines: one found, one of the owner's, one left
mkdir -p .vid/next; cat > "$D" <<'EOL'
design S04 | owner | tests: ROW-002 | quote: "The backup needs a technical design." (owner) | looked for: none | reaches: S05 | question: how the backup leaves the listings alone
design S06 | size | tests: ROW-021 | quote: "20,000 active jobs at once, a day each." (REQ-001) | looked for: D-001, ARCHITECTURE.md | reaches: S04, S05, the stored digests | question: how the day is kept for each
design S02 | once | tests: ROW-012 | quote: "never sent twice" (REQ-001) | looked for: D-002 | reaches: the stored digests | question: how a digest is not repeated | left: D-002 says how
steps=3 designs=3
EOL
sh "$RP" analyse > "$T/out" 2>&1 || fail 'the analysis with a look was refused'
said 'a look'
has 'the count' ' A reader looked for promises whose way of building is written nowhere, and found 1.'
has "the owner's ask" " In $(nm S04) {ref: S04} you asked for a technical design: \"The backup needs a technical design\". A wrong guess would reach $(nm S05) {ref: S05}. Nothing waits for it. \`/vid:vid-tech-design S04\` has ViD work it out."
has "the mark" " In $(nm S06) {ref: S06}: \"20,000 active jobs at once, a day each\". A wrong guess would reach $(nm S04) {ref: S04}, $(nm S05) {ref: S05}, the stored digests. Nothing waits for it. \`/vid:vid-tech-design S06\` has ViD work it out."
has 'what was left' " Looked at and left: $(nm S02) {ref: S02}, how a digest is not repeated — {ref: D-002} says how."
! grep -qF 'never sent twice' "$T/said" || fail 'a promise left is shown as one found'
case $(cat "$T/said") in "$(cat "$T/said0")"*) ;; *) fail 'what the reviewers said before it changed' ;; esac
grep -qF 'The backup needs a technical design' .vid/pages/REPLAN-PAGE.html || fail 'the rendered page does not hold them'
# the owner's asks alone: no reader ran
cp "$D" "$T/full"; { sed -n 1p "$T/full"; printf 'steps=0\tdesigns=1\n'; } > "$D"
# with it a publish's warning of a mark not settled, whose heads-up has a label of its own
cp "$P/warnings" "$T/wn"; printf 'design\tS04\tno text says how "the backup" is kept; S05 built twice\n' >> "$P/warnings"; sh "$RP" page > "$T/out" 2>&1 || fail 'the page could not be written again'
said 'the owner alone'; has "the owner's ask" ' you asked for a technical design: '; ! grep -qF 'A reader looked' "$T/said" || fail 'a reader is named that never ran'
grep -qF -- "- **Needs a technical design** {ref: S04}: no text says how \"the backup\" is kept" "$P/REPLAN-PAGE.md" || { cp "$P/REPLAN-PAGE.md" "$T/out"; fail 'the warning of a mark has no heads-up in plain words'; }
cp "$T/wn" "$P/warnings"
cp "$T/full" "$D"; sh "$RP" page > "$T/out" 2>&1 || fail 'the page could not be written again'
[ ! -s "$DS_LOG" ] && [ -f "$D" ] || { cp "$DS_LOG" "$T/out"; fail 'marks were recorded before the apply'; }
# the apply, the record refusing: said, kept, and it goes on
BH=$(cat "$P/block-hash"); RC=0; DS_REFUSE='line 2: no step S06' sh "$RP" apply --words 'Yes, apply it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && [ "$(cat .vid/tw/applied)" = "$(git rev-parse HEAD)" ] && [ -d .vid/next/applied-proposal ] || fail "a refused mark stopped the apply (exit $RC)"
grep -q '^done amend #' "$T/out" && grep -q '^done publish S06' "$T/out" || fail 'the posts after a refused mark were not made'
grep -qF 'designs not recorded: line 2: no step of the recorded plan — S09; they stay in .vid/next/designs, to run again once put right: sh checks/plan.sh designs read .vid/next/designs' "$T/out" || fail 'the refusal is not said with its reason and the command'
cmp -s "$D" "$T/full" || fail 'the refused marks are not kept as they were'
{ echo "designs read $D"; sed 's/^/  /' "$T/full"; echo "plan $BH"; echo 'posts 0'; } | cmp -s - "$DS_LOG" || { cp "$DS_LOG" "$T/out"; fail 'the marks were not handed over once, after the plan was recorded and before the posts'; }
# the apply's own proposal: on its page, recorded at its apply; the reader named the steps it judged in place of counting them
sed 's/^steps=3 /steps=S02 S04 S06 /' "$D" > "$T/nm" && cat "$T/nm" > "$D"
: > "$DS_LOG"; sed 's/leaves the listings as one read does/leaves the listings just as one read does/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md; g commit -qam 'ROW-013 reworded'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
sh "$RP" own > "$T/out" 2>&1 || fail 'the own proposal could not be made'; said 'the own proposal'
has 'the count' ' and found 1.'; has 'the mark' "In $(nm S06) {ref: S06}: \""; [ ! -s "$DS_LOG" ] || fail 'the own proposal recorded marks when it was made'
printf 'none\n' > "$T/none"; RC=0; if grep -qx pending "$P/review"; then set -- --review "$T/none"; else set --; fi
sh "$RP" apply --words 'Yes, apply this too' "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the own proposal's apply exited $RC"
grep -qx 'designs recorded' "$T/out" && grep -qF '    ViD plan: design S06:1 marked, size, ROW-021' "$T/out" && grep -q '^finding S04 .* design ROW-[0-9]* | owner | ' .vid/plan/ready && grep -q '^settled S02 .* none .*D-002 says how' .vid/plan/ready && [ "$(grep -c '^designs read' "$DS_LOG")" = 1 ] || fail 'the own proposal'"'"'s apply did not record the marks once'
[ ! -e "$D" ] || fail 'the recorded marks were left to be recorded again'
echo 'design-replan: ok'
