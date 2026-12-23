#!/bin/sh
# Purpose: selftest case — a correction says what was seen, what is right and what stays, and reaches every place that says the old (the
# testing strategy, part P), in GitHub auto and in GitHub manual, on the ticket writer's toy. land.sh draft: one that resets a row, or
# amends an item and resets none, its --why without one of the three words, or with one of them empty, refused, the missing words named, no
# draft made and the tree kept; with all three, made. Not asked: one that adds a row alone; one whose --why another verb begins (/vid add,
# /vid stage, /vid incorporate, /vid design and its round); one for a finding ViD ruled, for one the owner chose among a stage's low ones,
# for a part a deploy gate shows, for an architecture correction agreed; asked for a finding the owner ruled. And the texts, when the
# plugin's skills are beside checks/: vid-fix's door and develop's commit say the three words, where a correction starts and the notes
# first; the whole-set review's delta reads the five places, each line planted out and convicted. Env: CHECKS.
# selftest-reads: the files skills/vid-fix/SKILL.md skills/vid-create-prd/passes/whole-set-review.md — the texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"   # a home of the case's own
. "$CHECKS/selftest/fixtures/tw-toy.sh"
T=$T0; MODE=''; LS=$CHECKS/land.sh; DR=.vid/decide/drafts; QD=.vid/decide/queue; ASK='does not say'
fail() { echo "correction-reach${MODE:+ ($MODE)}: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }
ld() { RC=0; sh "$LS" draft --review "$T/rv" "$@" > "$T/out" 2>&1 || RC=$?; }
put_back() { git checkout -q -- .; }; n_() { ls "$DR" 2>/dev/null | grep -c . || :; }
# each change, in the working tree: a row reset; an item amended, no row reset; a row added alone
reset() { sed '/^ROW-003 |/s/ shows the saved search/ shows the saved search at once/' INVENTORY.md > "$T/i"; ! cmp -s "$T/i" INVENTORY.md || fail 'the toy: no row to reset'; cat "$T/i" > INVENTORY.md; }
amend() { { cat PRD.md; printf '\n### 2026-11-09 (the self-test)\n\n```vid-prd\n'; grep '^REQ-001 |' PRD.md | sed 's/^REQ-001 |/REQ-001 AMENDED |/; s/arrive in one day/arrive in one day, or one is sent before eight/'; printf '```\n'; } > "$T/p"; cat "$T/p" > PRD.md; }
add() { awk '{ print } /^ROW-020 \|/ { print "ROW-021 | behavior | REQ-001 | (process) | n/a | A job read twice in a day is listed once. Fails if it is listed twice. | REQ-001 | owed: spec-only — ticket" }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; }
asked() { _w=$1; shift; k=$(n_); ld "$@"; [ "$RC" = 1 ] || fail "not refused ($RC): $_w"; ok "$ASK"; [ "$(n_)" = "$k" ] || fail "a draft was made: $_w"; [ -n "$(git status --porcelain -- PRD.md INVENTORY.md)" ] || fail "the tree was not kept: $_w"; }
made() { _w=$1; shift; ld "$@"; [ "$RC" = 0 ] || fail "refused ($RC): $_w"; ok '^draft [0-9]'; [ -z "$(git status --porcelain -- PRD.md INVENTORY.md)" ] || fail "the tree was not put back: $_w"; }
W='seen: the search shows late ; right: it shows at once ; stays: what it holds'
for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T"; cd "$T0"; : > "$T/out"
tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
[ "$MODE" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
printf 'none\n' > "$T/rv"; mkdir -p "$QD"; printf 'left: nothing | the toy\n' > "$T/map"
# asked: each word missing, or with nothing after it
reset; asked 'none of the three' --why 'the search shows at once'; ok 'does not say seen, right and stays;'
asked 'no seen' --why 'right: at once ; stays: what it holds'; ok 'does not say seen;'
asked 'no right' --why 'seen: late ; stays: what it holds'; ok 'does not say right;'
asked 'no stays' --why 'seen: late ; right: at once'; ok 'does not say stays;'
asked 'nothing after right' --why 'seen: late ; right: ; stays: what it holds'; ok 'does not say right;'
asked 'no why at all'
made 'all three' --why "$W"; grep -qxF "$W" "$DR/$(ls "$DR" | sort -n | tail -n 1)/why" || fail 'the draft lost its words'
amend; asked 'an item amended' --why 'REQ-001 amended'; made 'an item amended, the three said' --why "/vid fix: $W (the owner: before eight)"
# not asked: a row added alone
add; set -- --why 'a job read twice'; if [ "$MODE" = auto ]; then sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S02 .*rows: [^|]*RULE-005\) /\1 ROW-021 /; s/^\(needs ROW-001 .*RULE-005\) /\1 ROW-021 /' > "$T/plan"; set -- "$@" --plan "$T/plan"; fi; made 'a row added alone' "$@"
# not asked: another verb's, each with the row reset
for v in '/vid add:' '/vid design round:' '/vid design:'; do reset; made "$v" --why "$v as the owner said"; done
reset; made '/vid incorporate:' --why '/vid incorporate: as the owner said' --map "$T/map"
reset; ld --why '/vid stage: two stages'; ! grep -q "$ASK" "$T/out" || fail "a re-cut was asked for the three words"; put_back
# not asked: ViD's own ruling, the owner's choice among a stage's low ones, a deploy gate's part, an architecture correction agreed
an() { printf '2026-11-15T10:00:00Z\t%s\t%s\t%s\t%s\tto the door\n' "$@" >> "$QD/answers"; }
an finding:7:1 row 'breaks REQ-001' RM; an finding:7:2 fix 'as they say' owner; an stage:1:1:lows 'act 1' 'the late one' owner; an finding:8:1 row 'the late one' owner
for k in finding:7:1 finding:8:1 'later:ROW-3:[2]' own:1.1; do reset; made "--for $k" --why 'the row as it should read' --for "$k"; done
reset; asked "a finding the owner ruled" --why 'the row as it should read' --for finding:7:2; asked 'one of two the owner ruled' --why 'the row as it should read' --for finding:7:1,finding:7:2; put_back
done
MODE=''; cd "$T0"; S=$CHECKS/../skills
[ -d "$S" ] || { echo 'correction-reach: ok (the texts are not beside checks/)'; exit 0; }
F=$S/vid-fix/SKILL.md; D=$S/vid-create-prd/passes/whole-set-review.md
one() { tr '\n' ' ' < "$1" | sed 's/  */ /g'; }
has() { one "$1" | grep -qF -- "$2"; }
fix_t() { cat <<'L'
seen: <what was seen> ; right: <what is right> ; stays: <what stays as it is>
**Where a correction starts.** Only a criterion is wrong
the correction's commit message says them
The notes of the item come first
L
}
del_t() { cat <<'L'
INVENTORY.md whole
the contracts of ARCHITECTURE.md
DECISIONS.md, the dev side's recorded decisions among them
the rows of the open tickets
names each line that still says the old
L
}
fix_t | while IFS= read -r l; do has "$F" "$l" || fail "vid-fix does not say: $l"; done
sed -n '/^## Delta mode/,/^## The inventory\|^## Three/p' "$D" > "$T0/delta"; del_t | while IFS= read -r l; do has "$T0/delta" "$l" || fail "the delta brief does not say: $l"
  one "$T0/delta" | awk -v l="$l" '{ p = index($0, l); print substr($0, 1, p - 1) substr($0, p + length(l)) }' > "$T0/cut"; ! has "$T0/cut" "$l" || fail "planted out, still there: $l"; done
sed -n '/^receives:/p' "$D" | grep -qF "INVENTORY.md whole and the open tickets' writings" && has "$F" 'INVENTORY.md whole and the writings of the open tickets' || fail 'the reviewer is not handed what it searches'
echo 'correction-reach: ok'
