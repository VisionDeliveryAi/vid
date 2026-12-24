#!/bin/sh
# Purpose: selftest case — an answer already given lands a request's draft, with no second question, as it lands one made here (docs/specs/THREE-LAYERS-2-SPEC.md, R6): in GitHub auto and GitHub manual, a clear finding ViD ruled by the spec, its new row placed, by `--by RM yes <the
# requirement>`; and a disputed criterion, its one line in the words the owner saw and the A- row of their answer, by the key of that answer. The owner's list gets no line for either, the request is over, and the commits say whose yes it was. Env: CHECKS.
# selftest-limit: 1800 s — four landings
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-by-spec: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
TB=$(printf '\t'); Q=.vid/decide/queue; D=.vid/decide/drafts; ans() { printf '2026-12-01T10:00:00Z\t%s\t%s\t%s\t%s\tanswered\n' "$@" >> $Q/answers; echo "$1" >> $Q/doors; }
land_() { N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); [ "$RC" = 0 ] && [ -n "$N" ] || fail "$MODE: $1: no draft (exit $RC)"; H0=$(git rev-parse HEAD); sh "$CHECKS/queue.sh" answer "draft:$N" --by RM yes "$2" > "$T/out" 2>&1 || fail "$MODE: $1 did not land on the answer given"; [ -f "$D/$N/landed" ] && ! grep -q "^draft:$N$TB" $Q/ids 2>/dev/null || [ "$1" = 'the finding' ] && [ -f "$D/$N/landed" ] || fail "$MODE: $1: a second question"
  AS list; [ ! -s "$T/out" ] && [ "$(as_st "$K")" = 'done' ] || fail "$MODE: $1 landed, and the request is not over"; as_clean "$1"; }
for m in auto manual; do as_toy $m; grep -q '^## Appends' PRD.md || { printf '\n## Appends\n' >> PRD.md; ch_quick appends; [ $m = auto ] || git rev-parse HEAD > .vid/tw/applied; }
  ans finding:12:1 row 'breaks REQ-001: a job is listed twice in one digest | no row: ROW-001, which compares one day with another | no answer against' RM
  as_open fix finding:12:1 finding:12:1; as_does 'ch_put "behavior | REQ-001 | anonymous | n/a | One digest lists a job once. Fails if one digest lists a job twice. | REQ-001 | owed: spec-only — ticket | origin: REQ-001"' '/vid fix: seen: a job twice ; right: once ; stays: the rest (ViD, by the spec: breaks REQ-001)'
  AS take "$K"; if [ $m = auto ]; then [ "$RC" = 4 ] || fail "auto: no place (exit $RC)"; ch_plan "$NR"; AS take "$K" --plan "$T/blk"; [ "$RC" = 3 ] || fail "auto: no reading of its step (exit $RC)"; AS reviewed "$K" "$T/rv"; AS take "$K"; fi; land_ 'the finding' REQ-001
  git log --format=%B "$H0..HEAD" | grep -qx "ViD's yes, by the spec: \"REQ-001\"" && grep -q "^$NR " INVENTORY.md || fail "$m: whose yes, or its row"
  # the disputed criterion: the row's words as the owner saw them, their answer an A- row
  L=$(grep '^ROW-007 ' INVENTORY.md); N7=$(printf '%s\n' "$L" | sed 's/with no sign-in/with at most one sign-in/'); [ "$L" != "$N7" ] || fail 'no new words'; OW='One sign-in is fine, say so'; mkdir -p $Q/dispute; printf 'criterion: ROW-007\nline: %s\nnew-line: %s\nrecommend: loosen — REQ-002 allows it\nexample: one\n' "$L" "$N7" > $Q/dispute/12-3; ans question:12:3 loosen "$OW" owner
  as_open fix question:12:3 question:12:3; as_says 'nothing ROW-007: it says so'; AS take "$K"; [ "$RC" = 1 ] && grep -q "^ask-back $K — a disputed criterion is settled by a draft alone" "$T/out" || fail "$m: nothing to change settled a disputed criterion (exit $RC)"; AS again "$K" 'draft the answer'; as_folder; AN=$(($(sed -n 's/^A-0*\([0-9]*\) .*/\1/p' PRD.md | sort -n | tail -n 1 | grep . || echo 0) + 1)); AN=$(printf 'A-%03d' "$AN")
  export N7 AN OW; as_does 'awk '"'"'/^ROW-007 / { print ENVIRON["N7"]; next } { print }'"'"' INVENTORY.md > "$T/ri" && cat "$T/ri" > INVENTORY.md; printf "\n### 2026-12-01 (the self-test)\n\n\`\`\`vid-prd-answers\n%s | human | 2026-12-01 | Q: is the criterion loosened? | A: %s | settles: REQ-002\n\`\`\`\n\nreview: delta, round 1, 0 findings\n" "$AN" "$OW" >> PRD.md' 'a disputed criterion; seen: it refuses a right product ; right: the words the owner saw ; stays: the rest'
  AS take "$K"; land_ 'the criterion' question:12:3; git log --format=%B "$H0..HEAD" | grep -qx "Owner: \"$OW\"" && grep -q '^ROW-007 .*with at most one sign-in' INVENTORY.md && ! grep -q "^draft:$N$TB" $Q/ids 2>/dev/null || fail "$m: the criterion's landing"
done
