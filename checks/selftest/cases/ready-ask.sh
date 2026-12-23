#!/bin/sh
# Purpose: selftest case — DevAgent asks with its gaps (the testing strategy, amendment 1, R), a text case with one reading of ViD's. The dev
# manager's ask runs `run.sh ready` before `vid: decide <head>`; a missing report, fault folder, grade or sort is run once in that ask's
# round and, still open, asked with its line; a row with no case is asked at once with its gap line, its case going into the fix round that
# follows; the gap lines go under the ask, word for word. The test manager's rules name the command and its exits. ViD reads an ask by its
# first line alone, so the same ask with gap lines under it is read the same, and the decision is the same. Skips where devagent/ is
# absent. Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md, devagent/test-manager/SKILL.md — the documents it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
D=$CHECKS/../devagent/agents/dev-manager.md; S=$CHECKS/../devagent/test-manager/SKILL.md
fail() { echo "ready-ask: $*" >&2; exit 1; }
A=$(grep '^\*\*The reached rows,\*\*' "$D" || true); [ -n "$A" ] || fail "dev-manager.md has no paragraph of the ask"
for w in 'sh run.sh ready --setup <record> --ticket <n> --pr <p> --head <the head>' 'that every row has a case in the head report' 'once in this ask' 'then `ready` again' \
  '`gap <row> — no case of it in the results`' 'do not hold the ask for it' 'the fix round that follows' 'decision reads `question open`: no step for it' 'under it each gap line still open, word for word' \
  "ViD's decision is the same with or without them" '`ready` never means accepted'; do printf '%s' "$A" | grep -qF -- "$w" || fail "the ask lacks: $w"; done
r=${A%%sh run.sh ready*}; g=${A%%'`gh pr ready <p>`'*}; [ "${#r}" -lt "${#g}" ] || fail 'the ask asks before its check'
T7=$(grep '^7\. \*\*The ask\.\*\*' "$S" || true); for w in 'sh run.sh ready --setup <record> --ticket <n> --pr <p> --head <the head' 'read only' 'starts nothing' '`ready`, exit 0' 'exit 1' 'exit 2'; do
  printf '%s' "$T7" | grep -qF -- "$w" || fail "the test manager's ask lacks: $w"; done
# ViD's one reading of an ask: the first lines of a pull request's comments; the gap lines under it change nothing
ASKF=$(sh -c 'HERE=$CHECKS; . "$CHECKS/lib.sh"; printf "%s" "$ASKF"' 2>/dev/null || :)
X=0123456789abcdef0123456789abcdef01234567
c1=$(printf 'vid: decide %s\nby: MR\n' "$X"); c2=$(printf 'vid: decide %s\nby: MR\ngap ROW-001 — no case of it in the results\ngap ticket — no sort report\n' "$X")
rd() { printf '%s\001%s\n' 'DM: a note' "$(printf '%s\n' "$1" | head -n 1)" | awk -F'\t' "$ASKF"'{ print askd($0), AK, AKD }'; }
[ -n "$ASKF" ] && [ "$(rd "$c1")" = "1 $X 0" ] && [ "$(rd "$c2")" = "$(rd "$c1")" ] || fail 'an ask with gap lines is read otherwise'
echo 'ready-ask: ok'
