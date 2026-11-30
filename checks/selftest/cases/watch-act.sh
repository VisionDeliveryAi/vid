#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH EW-3, the four actions and their forms, on watch-cards' fixture (fixtures/watch-project.sh):
# `post checked` makes the engineer's log for the stage once (its body the one line) and adds one comment a call, three ticked ids
# one comment of three lines; `post probe` refuses a body without `observed:` and posts one with it; `check` passes a whole defect and
# refuses each shape (code or a path outside where:, a defect with no evidence, a gap with no breaks-if:, a decision with no
# proposal:, a ruling from anyone but the board's team lead, a field out of its form), one field marked ✗ each; `post finding` opens
# nothing that check refused and opens a whole one as one issue with the watch label and its body as checked; `post decision` posts
# EN: decision on the open pull request of the engineer's own DevAgent's ticket, two keys never the same, and is refused on another
# DevAgent's ticket, on a merged one, for a login the registry does not name, and with the board's mode: manual. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-act: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,30p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; [ -f "$WS" ] || fail 'there is no checks/watch.sh'
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
ws() { RC=0; ( cd "${WD:-$T/w}" && FAKE_GH_LOGIN=$(sed -n 's/^login: //p' watch-note.txt) sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
nw() { wc -l < "$T/gh/writes" 2>/dev/null | tr -d ' ' || echo 0; }; : > "$T/gh/writes"
ncm() { ls "$T/gh/issues/$1/comments" 2>/dev/null | grep -c . || true; }
# Log: cara-eng's first check makes her stage 1 log, once
wp_note cara-eng t "$T/wc"; WD=$T/wc; ws refresh; [ "$RC" = 0 ] || fail "refresh exited $RC"
ws post checked 'D-001' fine 'the limit is the spec'"'"'s own'; [ "$RC" = 0 ] || fail "post checked exited $RC"
L=$(for d in "$T"/gh/issues/*; do [ "$(head -n 1 "$d/body")" = 'vid: watch log cara-eng stage 1' ] && echo "${d##*/}"; done; true)
[ "$(printf '%s\n' "$L" | grep -c .)" = 1 ] || fail "the log was made $(printf '%s\n' "$L" | grep -c .) times, not once"
[ "$(cat "$T/gh/issues/$L/body")" = 'vid: watch log cara-eng stage 1' ] || fail 'the log body holds more than its one line'
grep -qx 'vid:watch' "$T/gh/issues/$L/labels" || fail 'the log does not carry the watch label'
ws post checked 'q#10:2' doubt 'the default was never shown to the owner'
[ "$(ncm "$L")" = 2 ] || fail "two calls made $(ncm "$L") comments on the log, not 2"
ws post checked 'D-002' 'ac#11 ROW-4' 'si ROW-1@#9' fine 'all three read in the records'; [ "$(ncm "$L")" = 3 ] || fail 'three ticked ids were not one comment'
K=$(ncm "$L"); [ "$(cat "$T/gh/issues/$L/comments/$K")" = "checked: D-002 fine — all three read in the records
checked: ac#11 ROW-4 fine — all three read in the records
checked: si ROW-1@#9 fine — all three read in the records" ] || fail "three ticked ids are not one line each: $(cat "$T/gh/issues/$L/comments/$K")"
[ "$(for d in "$T"/gh/issues/*; do head -n 1 "$d/body"; done | grep -c '^vid: watch log cara-eng stage 1$')" = 1 ] || fail 'a later check made a second log'
ws post checked 'ac#11' raised 'the finding is opened'; [ "$RC" != 0 ] || fail 'raised with no #<n> was posted'
ws post checked 'D-999' fine 'no such card'; [ "$RC" != 0 ] || fail 'a check of a card that does not exist was posted'
# Probe: the form, attempt 1
printf '%s\n' 'vid: probe si ROW-1@#4 attempt 1' 'claim: the local mail file hides a bounce' 'conditions: the toy stack, a bad address' \
  'refutes: a bounce is written' 'confirms: nothing is written' 'control: a good address writes one message' 'budget: one hour' \
  "commit: $WP_H4" 'environment: the toy stack, started by hand' 'run: twice' '```' 'send one message to a bad address' '```' > "$T/probe"
n=$(nw); ws post probe 'si ROW-1@#4' "$T/probe"; [ "$RC" != 0 ] || fail 'a probe without observed: was posted'; [ "$(nw)" = "$n" ] || fail 'a refused probe wrote to GitHub'
echo "observed: $WP_H4 confirmed — nothing is written for a bad address" >> "$T/probe"
ws post probe 'si ROW-1@#4' "$T/probe"; [ "$RC" = 0 ] || fail "a whole probe was refused: $(cat "$T/out")"
[ "$(head -n 1 "$T/gh/issues/$L/comments/$(ncm "$L")")" = 'vid: probe si ROW-1@#4 attempt 1' ] || fail 'the probe is not on the log'
# check: a whole defect, then each shape refused, one field marked each
fnd() { { echo 'vid: watch finding'; echo "kind: ${1:-defect}"; echo 'stage: 1'; echo 'about: si ROW-1@#4, ROW-1, #3'; echo "promise: ${2:-a message to a bad address is reported to the sender}"
  echo "breaks-if: ${3:-a person never learns the message was not sent}"; echo "saw: ${4:-nothing is reported for a bad address}"; echo "where: $WP_H4, the mail sender"
  echo "evidence: ${5:-https://github.com/owner/code/issues/$L#issuecomment-1 confirmed}"; echo "proposal: ${6:-}"; echo 'same-as: none'; echo 'hold: no'; [ -z "${7:-}" ] || echo "ruling: $7"; } > "$T/f"; }
fnd; ws check "$T/f"; [ "$RC" = 0 ] || fail "a whole defect did not pass check: $(cat "$T/out")"; ! grep -q '✗' "$T/out" || fail 'a whole defect drew a ✗'
grep -q '^✓ kind$' "$T/out" && grep -q '^✓ where$' "$T/out" || fail 'check does not print a ✓ line a field'
one() { ws check "$T/f"; [ "$RC" != 0 ] || fail "check passed $1"; [ "$(grep -c '^✗ ' "$T/out")" = 1 ] && grep -q "^✗ $2 — " "$T/out" || fail "check of $1 did not mark $2 alone: $(grep '^✗' "$T/out" | paste -sd ';' -)"; }
fnd defect '' '' 'the page prints {title} in place of the name'; one 'code outside where:' saw
fnd defect 'a list is never kept in src/lists.txt'; one 'a path outside where:' promise
fnd defect '' '' '' ' '; one 'a defect with no evidence' evidence
fnd gap '' ' ' '' ' '; one 'a gap with no breaks-if:' breaks-if
fnd decision '' '' '' ' ' ''; one 'a decision with no proposal:' proposal
fnd evidence '' '' '' '' '' 'keep the default'; one 'a ruling from another login than the team lead' ruling
fnd bogus; one 'a kind out of its form' kind
fnd defect '' '' '' '/tmp/probe.txt confirmed'; one 'a path in evidence:' evidence
fnd defect '' '' '' 'see {the probe} confirmed'; one 'code in evidence:' evidence
WL=$T/wl; wp_note lead-eng s "$WL"; WD=$WL ws refresh; fnd evidence '' '' '' '' '' 'keep the default'; WD=$WL ws check "$T/f"; WD=$T/wc
[ "$RC" = 0 ] || fail "the team lead's ruling on kind evidence was refused: $(grep '^✗' "$T/out")"
fnd defect '' '' '' '' '' 'keep it'; WD=$WL ws check "$T/f"; WD=$T/wc; grep -q '^✗ ruling — ' "$T/out" || fail "the lead's ruling on a defect was not refused"
# post finding: nothing check refused reaches GitHub; a whole one is one issue, its body as checked
fnd defect '' '' 'the page prints {title}'; n=$(nw); ws post finding "$T/f"; [ "$RC" != 0 ] && [ "$(nw)" = "$n" ] || fail 'post finding opened a body check refused'
fnd; cp "$T/f" "$T/whole"; ws post finding "$T/f"; [ "$RC" = 0 ] || fail "post finding refused a whole defect: $(cat "$T/out")"
F=$(for d in "$T"/gh/issues/*; do [ "$(head -n 1 "$d/body")" = 'vid: watch finding' ] && echo "${d##*/}"; done; true)
[ "$(printf '%s\n' "$F" | grep -c .)" = 1 ] || fail 'post finding did not open one issue'
cmp -s "$T/gh/issues/$F/body" "$T/whole" || fail 'the finding opened is not the body checked'; grep -qx 'vid:watch' "$T/gh/issues/$F/labels" || fail 'the finding lacks the watch label'
# Decide: ana-eng, DevAgent s's engineer, on #10: on its open pull request #11, two keys distinct
n11=$(ls "$T/gh/prs/11/comments" | grep -c .); WD=$T/w; ws refresh
ws post decision '#10' 'retry a failed save twice' 'one retry hides a flaky disk'; [ "$RC" = 0 ] || fail "post decision on her own DevAgent's ticket was refused: $(cat "$T/out")"
ws post decision '#10' 'log each retry' 'the retries must be seen'; [ "$RC" = 0 ] || fail 'a second decision was refused'
[ "$(ls "$T/gh/prs/11/comments" | grep -c .)" = $((n11 + 2)) ] || fail 'the decisions are not on pull request #11'
k1=$((n11 + 1)); k2=$((n11 + 2)); B=$T/gh/prs/11/comments
sed -n 1p "$B/$k1" | grep -qE '^EN: decision ana-eng-20[0-9-]{8}T[0-9:]{8}Z(-[0-9]+)?$' || fail "the decision's first line is not its key: $(sed -n 1p "$B/$k1")"
[ "$(sed -n 2p "$B/$k1")" = 'retry a failed save twice | why: one retry hides a flaky disk' ] && [ "$(sed -n 3p "$B/$k1")" = 'by: ana-eng' ] && [ "$(wc -l < "$B/$k1" | tr -d ' ')" = 3 ] || fail "the decision is not in its form: $(cat "$B/$k1")"
[ "$(sed -n 1p "$B/$k1")" != "$(sed -n 1p "$B/$k2")" ] || fail 'two decisions share one key'
n=$(nw); ws post decision '#12' 'cache shares' 'speed'; [ "$RC" != 0 ] && [ "$(nw)" = "$n" ] || fail "a decision on another DevAgent's ticket was posted"
ws post decision '#3' 'one process' 'simpler'; [ "$RC" != 0 ] && [ "$(nw)" = "$n" ] || fail 'a decision on a merged ticket was posted'
wp_note zed-eng s "$T/wz"; WD=$T/wz ws refresh; WD=$T/wz ws post decision '#10' 'retry' 'why not'; [ "$RC" != 0 ] && [ "$(nw)" = "$n" ] || fail 'a decision by a login the registry does not name was posted'
sed 's/^mode: auto$/mode: manual/' "$T/gh/issues/2/body" > "$T/b2" && cp "$T/b2" "$T/gh/issues/2/body"; WD=$T/w; ws refresh
ws post decision '#10' 'retry' 'why'; [ "$RC" != 0 ] && [ "$(nw)" = "$n" ] && grep -q 'manual' "$T/out" || fail "a decision was posted with the board's mode: manual"
echo 'watch-act: ok'
