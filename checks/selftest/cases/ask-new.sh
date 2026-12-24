#!/bin/sh
# Purpose: selftest case — a request is taken only when who writes the spec can act on it without the plan, and one is open for an item at a time
# (docs/specs/THREE-LAYERS-2-SPEC.md, R3). Refused, nothing kept: no want, no verb or one of no name, no item, a field twice, words before the first field, an
# incorporation with no record, one HEAD does not hold, or one that is a link; the plan's block, a step by its word or its name, a ticket's number in want, touches
# or stays, while item, for, words and because may name them, and a screen whose id a step has too is no step. An item, or a key, an open request has is refused naming
# that one: an open question of PRD.md named twice, in other letters too; it may be asked again once the first is over. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-new: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"; pt_toy "$T/toy" > /dev/null; git init -q; git add PRD.md INVENTORY.md; git commit -qm spec; mkdir -p .vid/tw .vid/decide; echo 'spec-writer: helper' >> .vid/tw/settings; MODE=auto; P=$PWD
no() { [ "$RC" = 1 ] && grep -q "refused — .*$2" "$T/err" && [ ! -s .vid/tw/asks/log ] && [ -z "$(ls .vid/tw/asks 2>/dev/null | grep -v '^log$')" ] || fail "$1 (exit $RC)"; }
as_rq fix 'finding:12:1' 'finding:12:1'; cp "$T/rq" "$T/good"; w() { "$@" "$T/good" > "$T/rq"; AS new "$T/rq"; }
w grep -v '^want:'; no 'no want' 'want'; w grep -v '^verb:'; no 'no verb' 'verb'; w sed 's/^verb:.*/verb: mend/'; no 'a verb of no name' 'mend'; w grep -v '^item:'; no 'no item' 'item'; w sed 's/^stays:.*/want: more/'; no 'a field twice' 'want: is there twice'; w sed '1s/.*/please/'; no 'words before a field' 'names no field'
w sed 's/^verb:.*/verb: incorporate/'; no 'an incorporation with no record' 'record'; as_rq incorporate x '' 'record: papers/none.md'; AS new "$T/rq"; no 'a record not at HEAD' 'papers/none.md'; as_rq incorporate x '' 'record: https://github.com/acme/hub/blob/0123/a.md'; AS new "$T/rq"; no 'a record that is a link' 'link'
S=$(sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | awk '$1 == "step" { print $2 }' | tail -n 1); for x in 'the words of ticket 12' 'as in #12' 'what step S9 shows' '```vid-plan' 'step S02 | rows: ROW-002' "whatever $S brings"; do for f in want touches stays; do w sed "s/^$f:.*/$f: $x/"; no "'$x' in $f" "$f: "; done; done
# taken: the plan named where it may be, a screen that shares a step's id
mkdir -p design; echo 'screen S01: the list' > design/screens.md; git add design; git commit -qm screens; sed "s/^want:.*/want: the screen S01 says it at once/; s/^because:.*/because: ticket 12, step $S, saw it/; s/^words:.*/words: \"as #12 says\"\\
and a line more/" "$T/good" > "$T/rq"; AS new "$T/rq"; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'ask 1' ] && cmp -s "$T/rq" .vid/tw/asks/1/request || fail "a good request (exit $RC)"
two() { [ "$RC" = 1 ] && grep -q "request $1 answers" "$T/err" && [ "$(ls .vid/tw/asks | grep -v '^log$' | wc -l | tr -d ' ')" = "$2" ] || fail "$3 (exit $RC)"; }
as_rq fix 'finding:12:1'; AS new "$T/rq"; two 1 1 'the item, with no key'; as_rq fix 'other' 'own:4, finding:12:1'; AS new "$T/rq"; two 1 1 'a key alone'
as_rq fix 'OQ-3'; AS new "$T/rq"; [ "$(cat "$T/out")" = 'ask 2' ] || fail 'the question of PRD.md'; as_rq add 'oq-3'; AS new "$T/rq"; two 2 2 'the question named again'
as_rq fix 'the owner: the   footer in green'; AS new "$T/rq"; [ "$(cat "$T/out")" = 'ask 3' ] || fail 'free words'; as_rq fix 'The owner: the footer in green'; AS new "$T/rq"; two 3 3 'the same words again'
AS here 2; [ "$RC" = 0 ] && [ "$(as_st 2)" = done ] || fail here; as_rq add 'OQ-3'; AS new "$T/rq"; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'ask 4' ] || fail "asked again once the first is over (exit $RC)"
printf 'notes\n' > docs.md; git add docs.md; git commit -qm rec; as_rq incorporate z '' 'record: docs.md'; AS new "$T/rq"; [ "$RC" = 0 ] || fail "a record at HEAD (exit $RC)"
