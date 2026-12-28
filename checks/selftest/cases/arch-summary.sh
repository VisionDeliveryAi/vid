#!/bin/sh
# Purpose: selftest case — the stage's summary says how each team decision stands with the architecture (ADR-1b §2.6). In GitHub auto and GitHub manual,
# on the toys of fixtures/arch.sh, stage 1's candidate planted: close.sh summary writes each `decided` fact of a team decision with a fourth field,
# after a tab: a reading's why; `in the architecture since <date>`; `left out of the architecture, your answer`; `waits for your answer, Q<n>`; `your
# yes is not in yet`; after a no, `asked to be put back, not sent yet`, then `…, task #<n>` once it is out, and `put back, task #<n>` only once it
# is merged. A team decision never read, and every other decision, keeps its three fields. Every decision is still a fact. Env: CHECKS.
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
fail() { echo "arch-summary: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/arch.sh"
askd() { sed -n 's/^asked \(Q[0-9]*\) own.*/\1/p' "$T/out"; }
facts() { sh "$CK/close.sh" summary --stage 1 > "$T/out" 2>&1 || fail "$M: the summary failed"; cp "$F/facts.txt" "$T/out"; }
st() { awk -F'\t' -v d="$1" '$1 == "decided" && $2 == d { f = 1; print (NF > 3) ? $4 : "-" } END { if (!f) print "no fact" }' "$F/facts.txt"; }
is() { _s=$(st "$1"); [ "$_s" = "$2" ] || fail "$M: $1 stands as '$_s', not '$2'"; }
for M in auto manual; do ar_toy "$M"; X=$(git rev-parse HEAD); F=.vid/decide/stage/1/1; mkdir -p "$F/d1" "$F/cs" "$F/w1"; printf 'commit\t%s\n' "$X" > "$F/ask"; echo "$X" > "$F/commit"; : > "$F/named"; : > "$F/passed"; : > "$F/d1/passed"; : > "$F/cs/passed"; echo 'no walk: this stage has no screens and no journey' > "$F/w1/none"
  printf 'stage-closed n=0 sha=000000000000 at=2026-11-10T00:00:00Z\n' >> .vid/metrics-events
  printf -- '- **D-008** the job id is a number | why: short | enforced: ticket 1 | scope: project | origin: dev-side\n' >> DECISIONS.md; git add DECISIONS.md; g commit -q --no-verify -m 'an old one'
  ar_merge 11 'one | why: a' 'two | why: b' 'three | why: c' 'four | why: d' 'five | why: e' 'six | why: f'; ar_rec; set -- $(sed -n 's/^decisions recorded pr=11 n=6 //p' "$T/out" | tr ',' ' '); [ $# = 6 ] || fail "$M: the toy's decisions"
  ar a read "$1" 'a name the document says nothing of'
  ar_move digest mail; ar_ask "$2"; ar q answer "$(askd)" yes 'go'; [ "$(ar_doc)" = mail ] || fail "$M: the yes did not land"
  ar_move mail web; ar_ask "$3"; ar q answer "$(askd)" no 'keep it'; ar a keep own:2 'the mail module owns them'; [ "$RC" = 0 ] || fail "$M: the keep was refused"; facts; is "$3" 'asked to be put back, not sent yet'
  ar a undo own:2 'Put them back' 'The owner keeps them there.' 'The mail module alone holds them.'; [ "$RC" = 0 ] || fail "$M: the undo was refused"; K=$(cat .vid/decide/queue/own-2/task)
  [ "$M" = auto ] || { facts; is "$3" 'asked to be put back, not sent yet'; ar a owed --end; has "the task $K is not sent"; sh "$CK/github.sh" tw-hand task "$K" --words 'send it' > "$T/out" 2>&1 || fail 'manual: the task was not sent'; }
  N=$(awk -v k="key=$K" '$1 == "published" && $4 == k { print $2 }' .vid/tw/log); [ -n "$N" ] || fail "$M: the task is not out"; facts; is "$3" "asked to be put back, task #$N"
  ar_move mail web; ar_ask "$4"; ar q answer "$(askd)" leave 'not there'
  ar_move mail web; ar_ask "$5"; Q5=$(askd)
  ar_move mail search; ar_ask "$6"; Q6=$(askd); mkdir -p .vid/decide/drafts/90; git rev-parse HEAD > .vid/decide/drafts/90/base; ar q answer "$Q6" yes 'go'; rm -rf .vid/decide/drafts/90
  facts; is "$1" 'a name the document says nothing of'; is "$2" "in the architecture since $(date -u +%Y-%m-%d)"; is "$4" 'left out of the architecture, your answer'; is "$5" "waits for your answer, $Q5"; is "$6" 'your yes is not in yet'; is D-008 -
  E=$(git show HEAD:DECISIONS.md | sed -n 's/^- \*\*\(D-[0-9]*\)\*\* .* | enforced: own:2 | .*/\1/p'); is "$E" -
  printf '15\t%s\tx\ty\n' "$N" >> .vid/decide/merges; facts; is "$3" "put back, task #$N"
done
exit 0
