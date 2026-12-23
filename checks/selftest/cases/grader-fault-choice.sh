#!/bin/sh
# Purpose: selftest case — where the planted fault goes, and the order of work around the early reader, in the dev side's texts (the testing
# strategy, part N). The grader picks the numbered failure that would do the most harm, or what its job note says must come true; one fault a
# test; each `doubts:` line answered, a grade without one sent back once. The test manager gives a row's open doubt to the breaks and every
# other to the two graders, starts the reader beside the builder and settles the doubts before the check, 15 minutes at most, none with no
# doubt. The builder runs the allowed case first, sends `refuses:`, `fact:` and `dispute:` lines up, and names each decision's text or says
# `new choice`, as the ticket's Decisions paragraph asks. The reader and the builder number a failure `(<n>)` and a case `[<n>]`. Each sentence, planted out of a copy, is convicted by name. Skips where devagent/
# is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/agents/grader.md, devagent/agents/builder.md, devagent/agents/test-reader.md, devagent/agents/test-author.md, devagent/agents/dev-manager.md, devagent/test-manager/SKILL.md, checks/writer.sh — the documents it reads by name
set -eu
R=$CHECKS/..; [ -d "$R/devagent" ] || { echo 'needs devagent/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; fail() { echo "grader-fault-choice: $*" >&2; exit 1; }
cat > "$T/want" <<'W'
devagent/agents/grader.md|that is the one that would do the most harm
devagent/agents/grader.md|where your job note gives what must come true for a row, that.
devagent/agents/grader.md|One fault a test.
devagent/agents/grader.md|`doubt <row> [<n>] answered — <why>`
devagent/agents/grader.md|A grade that leaves one out is sent back once.
devagent/test-manager/SKILL.md|for a row with a `break` line of the settled doubts that line's words, as what must come true, word for word
devagent/test-manager/SKILL.md|the rows of a `break` line `dm.sh doubts <n>` still prints and, at a later head
devagent/test-manager/SKILL.md|where the settled doubts print one, that `doubts:` block, word for word
devagent/test-manager/SKILL.md|`--doubts <that file>` too: a doubt named to the graders with no answer is refused
devagent/test-manager/SKILL.md|Then, once, one fresh grader in the first's blind copy
devagent/test-manager/SKILL.md|started when the red run has ended, at the same moment as the builder, which never waits for it
devagent/test-manager/SKILL.md|until 15 minutes from the builder's end and no longer
devagent/test-manager/SKILL.md|`none`: no wait, go on.
devagent/agents/dev-manager.md|`test-reader` (once a step ticket whose asks hold T5)
devagent/agents/dev-manager.md|its first line that line as it stands, `fact: <what> | touches: <rows or modules>`
devagent/agents/dev-manager.md|its first line `Question: criterion — <row> [<n>] — <the text's id and the words of it that count, or what was tried and what came of it>`
devagent/agents/test-reader.md|You run nothing and change nothing.
devagent/agents/test-reader.md|Look first at every `same:`, at what the author asked about, at the must-never-break rows
devagent/agents/test-reader.md|`doubt <row> [<n>] | <the wrong product that passes, or the right one that is refused> | <the smallest repair>`
devagent/agents/test-reader.md|`(<n>)` is the row's numbered failure; `[<n>]` its case of use. A doubt of a failure has `(<n>)` in that place.
devagent/agents/test-reader.md|Say only what you can make concrete: in a trial one good test in three was doubted by mistake.
devagent/agents/test-author.md|**never pushed**
devagent/agents/builder.md|Run the ordinary, allowed case of a row first (its `[<n>]` case where the ticket numbers them)
devagent/agents/builder.md|Before you hand back, one full build, and one run of the ticket's rows and its regression rows together.
devagent/agents/builder.md|`fact: <what> | touches: <rows or modules>`
devagent/agents/builder.md|Each names the text it rests on, or says `new choice`
checks/writer.sh|Each line names the text it rests on, or says new choice.
W
# miss <root>: each sentence a document lacks, by the line of the list; a document is read joined, its line breaks and indents one space
for f in $(cut -d'|' -f1 "$T/want" | sort -u); do mkdir -p "$T/r/${f%/*}"; tr '\n' ' ' < "$R/$f" | tr -s ' ' > "$T/r/$f"; done
miss() { while IFS= read -r l; do grep -qF -- "${l#*|}" "$1/${l%%|*}" || printf '%s\n' "$l"; done < "$T/want"; }
M=$(miss "$T/r"); [ -z "$M" ] || fail "missing: $M"
n=0; while IFS= read -r l; do n=$((n + 1)); f=${l%%|*}; mkdir -p "$T/p/${f%/*}"; cp -R "$T/r/." "$T/p/"
  W=${l#*|} awk 'BEGIN { w = ENVIRON["W"] } { while (i = index($0, w)) $0 = substr($0, 1, i - 1) substr($0, i + length(w)); print }' "$T/r/$f" > "$T/p/$f"
  miss "$T/p" | grep -qxF -- "$l" || fail "planted out and not convicted: $l"; done < "$T/want"
[ "$n" -ge 20 ] || fail "only $n sentences planted"
echo 'grader-fault-choice: ok'
