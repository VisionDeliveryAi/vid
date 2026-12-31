#!/bin/sh
# Purpose: selftest case — the script writes each reader's brief and shares a long list out (docs/specs/REQUIRED-STEPS-SPEC.md, rules 2 and 3). On a toy init convicts unless `inventory.sh lens
# --brief <pass>` prints for each reader one line, "Read <file> and do what it says.", and that page lists the pass's text word for word, the documents and its part as files, its scratch folder and its report's
# path; unless each file is at most 24,000 bytes, cut between lines, but for one longer line alone, and a requirement stands before its tests; unless every test stands in exactly one part, a part ends only where the first requirement changes, and all a brief gives in full is at most 250,000 bytes, but for one requirement's tests
# alone; unless one more reader takes the documents with a line for every test; unless the drawings' words go with the tests that name them. No brief holds an earlier finding; the owner's own
# answers all go, a draft or one given for the owner never among them; the choice reader's first return is blind to OVERVIEW.md and the second is refused before it; a pass takes no words of the
# caller's; the harm reader sees no answer about a line's harm; a later round holds the changed tests alone and what changed in the documents; a second reader's report is issued only where one is
# set up, and never waited for. The contract readers get the statement of what kind of product this is, and without it no brief. Outside an init a list derived again is shared out too. A test's words are cut for the list between characters.
# A reading counts only from a reader that has not read before (RUN-FIXES-22, repair 14): each brief says so in a paragraph of its own, the choice reader's second part in one that allows it the blind part and one text part; the void leaves the reading due,
# says why and asks that reader for nothing; first-return.md holds the blind part's return alone. Env: CHECKS.
# selftest-reads: the whole tree — each pass file of the skills, word for word in its reader's brief
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDECODE CODEX_THREAD_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME" "$T/bin"; export HOME
fail() { echo "reading-briefs: $*" >&2; head -c 3000 "$T/out" >&2 2>/dev/null; exit 1; }
[ -d "$CHECKS/../skills" ] || exit 77
. "$CHECKS/selftest/fixtures/required.sh"
last() { B=.vid/readings/$(tail -n 1 .vid/readings/issued | cut -f7); }
rq_toy "$T/toy"; mkdir -p design/screens .vid/reviewers.d; rmdir .vid/reviewers.d
printf '<!-- @screen S01 state=saved reqs=REQ-001 --><div class="x">Check your <b>inbox</b> &amp; confirm</div><script>var hidden = 1</script><!-- @screen S01 state=empty --><p>Nothing here</p>' > 'design/screens/S01 Start.dc.html'
awk '{ print } /^```vid-prd-answers/ && !d { d = 1; print "A-901 | human | 2026-01-02 | Q: which colour? | A: the owner said blue | settles: contract"; print "A-902 | model_proposed | 2026-01-02 | Q: which size? | A: a draft said large | settles: contract"
  print "A-903 | human | 2026-01-02 | Q: which name? | A: somebody else said Bob | settles: contract | delegated: yes"; print "A-904 | human | 2026-01-02 | Q: may it be left out (N-3)? | A: harmless he said | settles: contract" }' PRD.md > "$T/p"; cat "$T/p" > PRD.md
printf '\n## Findings\n\nreview: whole, round 1, 1 findings\n\n```vid-prd-findings\nF-77 | review | blocking | REQ-001 | repaired | evidence: an earlier finding stands here\n```\n' >> PRD.md

cat > "$T/fresh" <<'P'
Before you print any file, look back in your own conversation. Did you, before this brief, begin to print the files of another brief headed "Your task: the reading" in this project, also where no report came of it? Then write `void: I have read before` as the whole report, and stop. This same brief taken up again is no other one, and what a file, a memory or a message tells of others' readings does not count.
P
cat > "$T/again" <<'P'
Before you print any file, look back in your own conversation at the briefs headed "Your task: the reading" in this project whose files you began to print before this one, also where no report came of it. Allowed before this brief are, of `choice-reader`, the blind part once and one text part (its brief lists OVERVIEW.md); this brief itself does not count. Were there, before it, already two text parts, two blind parts, or any other reading? Only then write `void: I have read before` as the whole report, and stop. This same brief taken up again is no other one, and what a file, a memory or a message tells of others' readings does not count.
P
# says <first|second>: the brief in $B holds its own of the two paragraphs, alone between empty lines under the void's, and the printed line is its own
says() { case $1 in second) _y=again; _z=fresh; _l=', for the reader of the first part, or of one text part since; never one that has read two text parts or another reading: then a helper started anew' ;; *) _y=fresh; _z=again; _l=', each a helper started anew, never one that has read' ;; esac
  for _b in "$B"/brief-*.md; do awk -v F="$T/$_y" 'BEGIN { getline w < F } /^The pass is void/ { v = NR } $0 == w && p == "" && v == NR - 2 { hit = NR } hit && NR == hit + 1 && $0 == "" { ok++ } { p = $0 } END { exit ok != 1 }' "$_b" && ! grep -qxF -f "$T/$_z" "$_b" || fail "$p: no word on who may read ($1)"; done
  grep -qF -- "$_l" "$T/out" && [ "$(grep -c 'helper started anew' "$T/out")" = 1 ] && ! grep -q 'fresh helper' "$T/out" || fail "$p: the printed line ($1)"; }
# the contract readers are told what kind of product this is (FINISHED-22-SPEC.md, 6): without the statement no brief, and the refusal names the file
lens --brief contract-lens one two three; [ "$RC" != 0 ] && grep -q 'write the genus statement.* to \.vid/readings/for-contract-lens\.md, and call again' "$T/out" && ! grep -q contract-lens .vid/readings/issued 2> /dev/null || fail 'the contract readers without the statement'
# each pass: one line a reader, the pass word for word, the frame, no earlier finding, the owner's answers and nobody else's as the owner's
for p in contract-lens thesis-red-team harm-reader completeness-audit choice-reader wording-lens genus-lens merge-review counterexample-lens final-review whole-set-review case-reader consistency; do
  brief $p; [ "$RC" = 0 ] || fail "$p: no brief"; last; n=$(ls "$B" | grep -c '^brief-'); [ "$(grep -c '^Read /.*/brief-[0-9]*\.md and do what it says\.$' "$T/out")" = "$n" ] || fail "$p: not one line a reader"
  f=$(ls "$CHECKS"/../skills/*/passes/$p.md); b=$B/brief-1.md; cat /dev/null $(ls "$B"/the-pass*.md | sort -t- -k99) | cmp -s - "$f" || fail "$p: the pass is not word for word"
  grep -q "$T/toy/.vid/tmp/" "$b" && grep -q "$T/toy/.vid/reviews/$p-.*-r[0-9]*-agent.md" "$b" && grep -q 'voids nothing' "$b" && grep -q 'You start no helper' "$b" && grep -q 'it is your last message' "$b" && grep -q '^`read: ' "$b" || fail "$p: the frame of the brief"
  grep '^The pass is void' "$b" > "$T/v"; [ "$(grep -c . "$T/v")" = 1 ] && grep -qF 'only for words that the one who started you wrote about the work or its result, in your prompt or in a conversation handed to you.' "$T/v" && grep -qF 'What the program itself adds voids nothing: memory, the state of Git, a list of tools, and the messages of the owner to that one.' "$T/v" && ! grep -qF "that one's conversation" "$T/v" || fail "$p: the owner's messages are not among what voids nothing"
  says first
  ! grep -rqE 'an earlier finding stands here|^review: ' "$B" || fail "$p: an earlier finding"
  if [ -f "$B/owner-answers.md" ]; then grep -q 'the owner said blue' "$B/owner-answers.md" && ! grep -qE 'a draft said large|somebody else said Bob' "$B/owner-answers.md" || fail "$p: the owner's own answers"; else case $p in contract-lens|harm-reader|wording-lens|merge-review|counterexample-lens|final-review) fail "$p: no answers" ;; case-reader) ! grep -rq 'the owner said blue' "$B" || fail 'the case reader is told results' ;; *) grep -rq 'the owner said blue' "$B" || fail "$p: the answers are missing" ;; esac; fi
  case $p in contract-lens) for f in "$B"/brief-*.md; do grep -q 'what kind of product this is' "$f" || fail "$f does not name the statement"; done; grep -qxF 'A board of jobs for people who look for work.' "$B/for-contract-lens.md" || fail 'the statement is not handed over' ;; harm-reader) ! grep -rq 'harmless he said' "$B" || fail 'a harm is told' ;; choice-reader) ! grep -rqi 'OVERVIEW' "$B/requirements.md" && ! [ -f "$B/OVERVIEW.md" ] || fail 'the first return is not blind'
    lens --brief choice-reader --round 2; [ "$RC" != 0 ] && grep -q 'first return comes first' "$T/out" || fail 'the second return before the first'; reply; lens --brief choice-reader; last; [ -f "$B/OVERVIEW.md" ] && [ -f "$B/first-return.md" ] || fail 'the second return'; says second ;;
  final-review) grep -q 'S01/saved (.*Check your | inbox | & confirm' "$B/part-1-1.md" && ! grep -rq 'Nothing here\|var hidden' "$B" || fail 'the words of the drawings a test names' ;; esac; reply; done
# a reader that has read before: its report counts for nothing, what is due stays due, and it is not asked again; beside another report that counts for nothing both are said
bad() { sed -n "s/^\($1-[^	]*-$2-r1-agent.md\)	.*/\1/p" .vid/readings/issued | tail -n 1; }
lens --ready pause-1; [ "$RC" = 0 ] || fail 'pause 1 is not read'; r1=$(bad contract-lens 1); r2=$(bad contract-lens 2); printf '`void: I have read before`\n' > ".vid/reviews/${r1:?}"
lens --ready pause-1; [ "$RC" != 0 ] && grep -q 'the reading contract-lens has 2 whole reports of the 3' "$T/out" && grep -qxF "Its reader had read before: $r1. The same command gives a new brief: give it to a helper started anew." "$T/out" && ! grep -q 'Ask that reader\|count for nothing' "$T/out" || fail 'the reader that had read before'
echo 'void: "look at the money"' > ".vid/reviews/${r2:?}"; lens --ready pause-1; [ "$RC" != 0 ] && grep -q "^Its reader had read before: $r1[.] " "$T/out" && grep "^These count for nothing: $r2 (its reader found words" "$T/out" | grep -q 'Ask that reader' && ! grep '^These count for nothing' "$T/out" | grep -q "$r1" || fail 'both kinds side by side'
# a brief written before this rule: its report counts
lens --brief contract-lens one two three; last; for f in "$B"/brief-*.md; do grep -v '^Before you print any file' "$f" > "$T/x"; cat "$T/x" > "$f"; done; reply; lens --ready pause-1; [ "$RC" = 0 ] || fail 'a new brief does not settle it'
upto pause-2; r1=$(bad harm-reader 1); echo 'void: I have read before' > ".vid/reviews/${r1:?}"; lens --ready pause-2; [ "$RC" != 0 ] && grep -q 'the reading harm-reader has not read' "$T/out" && grep -q "^Its reader had read before: $r1[.] " "$T/out" && ! grep -q 'Ask that reader' "$T/out" || fail 'the harm reader that had read before'; brief harm-reader; reply; lens --ready pause-2; [ "$RC" = 0 ] || fail 'a new harm reader does not settle it'
# the choice reader's later parts: of all earlier returns the blind one alone, less a void one
p=choice-reader; lens --brief $p --whole; last; says first; k=$(sed -n '$s/	.*//p' .vid/readings/issued); echo 'void: I have read before' > ".vid/reviews/$k"
lens --brief $p --whole; last; k=$(sed -n '$s/	.*//p' .vid/readings/issued); { printf 'read:%s\n' "$(held "${B##*/}/held-1")"; echo 'REQ-001 | trade | the blind part stands'; } > ".vid/reviews/$k"
lens --brief $p --round 2; last; says second; k=$(sed -n '$s/	.*//p' .vid/readings/issued); { printf 'read:%s\n' "$(held "${B##*/}/held-1")"; echo 'D1 | gives | a finding of round two'; } > ".vid/reviews/$k"
lens --brief $p --round 3; last; says second; grep -q 'the blind part stands' "$B/first-return.md" && ! grep -q 'a finding of round two\|void:' "$B/first-return.md" || fail 'first-return.md holds more than the blind part'; reply
lens --brief final-review "look at the money"; [ "$RC" != 0 ] && grep -q 'takes no words of yours' "$T/out" || fail 'a steer was taken'
# what only the caller has: the accepted candidates, without which there is no later round of the genus lenses, and the recommended answers
lens --brief genus-lens --round 2 a b c d; [ "$RC" != 0 ] && grep -q 'for-genus-lens.md, and call again' "$T/out" || fail 'a later round without the accepted candidates'; echo 'a candidate already taken' > .vid/readings/for-genus-lens.md
lens --brief genus-lens --round 2 a b c d; last; grep -q 'already taken' "$B/for-genus-lens.md" && grep -q '^Mode: whole, round 2' "$B/brief-1.md" && ! grep -q 'blocking findings alone' "$B/brief-1.md" || fail 'the later round of the genus lenses'
lens --brief whole-set-review --round 2; grep -q 'readings/for-whole-set-review.md first' "$T/out" || fail 'the recommended answers are not asked for'; echo 'REQ-001 | keep it' > .vid/readings/for-whole-set-review.md; lens --brief whole-set-review --round 2; last; grep -q 'keep it' "$B/for-whole-set-review.md" || fail 'the recommended answers'
echo ':root { --a: 1px }' > design/tokens.css; lens --brief final-review --whole; last; grep -q 'tokens.css' "$B/brief-2.md" || fail 'the tokens of the design'; reply
lens --brief genus-lens; [ "$RC" != 0 ] || fail 'genus-lens without its experts'; lens --brief nothing; [ "$RC" != 0 ] || fail 'a pass that is not'

# a long list
awk '{ print } /^ROW-003 / && !d { d = 1; pad = sprintf("%1500s", ""); gsub(/ /, "ab ", pad); n = 1000
  for (g = 1; g <= 9; g++) { q = (g % 2) ? "REQ-001" : "REQ-002"; m = (g == 5) ? 70 : 15; for (i = 0; i < m; i++) print "ROW-" (++n) " | behavior | " q " | anonymous | n/a | Thing " n " " pad ". Fails if (1) not. | " q " | owed: spec-only — first stage | origin: domain" } }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md
sh "$CHECKS/inventory.sh" lens --lines | awk -F'\t' '$1 ~ /^(ROW|HOS|RULE)-/ { x = $1; sub(/-0+/, "-", x); print x }' | sort > "$T/ids"
for p in counterexample-lens final-review; do lens --brief $p --whole; [ "$RC" = 0 ] || fail "$p, long"; last; cat "$B"/held-* | awk -F'\t' '$1 == "item" { print $2 }' | grep -E '^(ROW|HOS|RULE)-' | sort > "$T/got"; cmp -s "$T/ids" "$T/got" || fail "$p: a test in no part, or in two"
  n=$(ls "$B" | grep -c '^brief-'); [ "$n" -ge 4 ] || fail "$p: $n readers"
  k=0; while [ $k -lt $((n - 1)) ]; do k=$((k + 1)); s=$(sed -n 's/^- `\([^/`]*\)`: .*/\1/p' "$B/brief-$k.md" | while IFS= read -r f; do wc -c < "$B/$f"; done | awk -v b="$(wc -c < "$B/brief-$k.md")" '{ s += $1 } END { print s + b }')
    if [ "$s" -gt 250000 ]; then [ "$(awk -F'\t' '$1 == "item" { print $3 }' "$B/held-$k" | grep -oE '(REQ|INV)-[0-9]+' | sort -u | wc -l | tr -d ' ')" = 1 ] || fail "$p: part $k gives $s bytes"; O=1; fi
    j=$((k + 1)); [ $j -ge "$n" ] || { a=$(tail -n 1 "$B/held-$k" | cut -f3 | grep -oE '(REQ|INV)-[0-9]+' | sed -n 1p); b=$(grep '^item' "$B/held-$j" | sed -n 1p | cut -f3 | grep -oE '(REQ|INV)-[0-9]+' | sed -n 1p); [ "$a" != "$b" ] || [ -z "$a" ] || fail "$p: part $k ends inside $a"; }; done
  [ "${O:-}" = 1 ] || fail 'the toy has no group over the limit'
  [ "$(cat "$B"/tests*.md | grep -cE '^(ROW|HOS|RULE)-')" = "$(wc -l < "$T/ids" | tr -d ' ')" ] && grep -q 'documents among themselves' "$B/brief-$n.md" && [ -f "$B/whole/PRD.md" ] || fail "$p: the reader of the documents"
  # the files: none over the size but one long line alone, none twice, none left out of its page, each requirement before its tests, the whole of a document in its pieces
  for f in "$B"/*.md; do case $f in */brief-*) continue ;; esac; [ "$(wc -c < "$f")" -le 24000 ] || [ "$(wc -l < "$f" | tr -d ' ')" = 1 ] || fail "$p: $f is too large"; grep -qF -- "- \`${f##*/}\`: " "$B"/brief-*.md || fail "$p: $f is on no page"; done
  ls "$B" | grep -q '^part-1-3' && [ -f "$B/tests-2.md" ] || fail "$p: nothing was cut"; cat "$B"/PRD*.md > "$T/doc"; cat /dev/null $(ls "$B"/tests*.md | sort -t- -k99) | wc -c | grep -qw "$(wc -c < "$B/whole/tests.md" | tr -d ' ')" || fail "$p: a document lost a line"
  sed -n '3p' "$B/part-1-1.md" | grep -q '^\(REQ\|INV\)-' || fail "$p: the requirement does not stand first"; awk -F'\t' '$1 == "item" && $6 == "" { exit 1 }' "$B/held-1" || fail "$p: a test in no file"; done
grep -q 'ARCHITECTURE.md' "$B/held-$n" || fail 'what the last reader names'; reply
# a list whose words are more than an environment holds
[ "$(sh "$CHECKS/readings.sh" kept | wc -c)" -gt 300000 ] || fail 'the toy is too small'; lens --read .vid/reviews/counterexample-lens-*; [ "$RC" = 0 ] || fail '--read of a long list'; lens; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'lens with a long list'; rm -f .vid/reviews/strength-read
awk -v n=30000 'BEGIN { x = "- "; for (i = 0; i < n / 5; i++) x = x "word "; print "A line before."; print x; print "A line after." }' >> ARCHITECTURE.md; lens --brief whole-set-review --round 2; lens --brief counterexample-lens --whole; last; ls "$B" | grep -q '^ARCHITECTURE-3' && [ "$(wc -l < "$B/ARCHITECTURE-2.md" | tr -d ' ')" = 1 ] || fail 'a longer line has no file of its own'

# the list of the reader of the whole is cut between characters, on every system alike: one of two and one of three bytes across the cut of a test, 140, and of a line of the checklist, 200
cp INVENTORY.md "$T/inv"; cp GRADING-CHECKLIST.md "$T/gc"; awk 'function x(n,   s) { s = ""; while (length(s) < n) s = s "x"; return s } { print } /^ROW-003 / { print "ROW-701 | behavior | REQ-002 | anonymous | n/a | " x(138) "éy. Fails if (1) not. | REQ-002 | owed: spec-only — first stage | origin: domain"; print "ROW-702 | behavior | REQ-002 | anonymous | n/a | " x(138) "€y. Fails if (1) not. | REQ-002 | owed: spec-only — first stage | origin: domain" }' "$T/inv" > INVENTORY.md
awk 'function x(n,   s) { s = ""; while (length(s) < n) s = s "z"; return s } BEGIN { print "- " x(188) "éy"; print "- " x(187) "€y" }' >> GRADING-CHECKLIST.md
lens --brief counterexample-lens --whole; last; cat "$B"/tests*.md > "$T/list"; iconv -f UTF-8 -t UTF-8 "$T/list" > /dev/null 2>&1 || fail 'a word is cut in the middle of a character'
for x in "ROW-701 .*| x*$" "ROW-702 .*| x*$" "checklist: z*$"; do grep -q "^$x" "$T/list" || fail "not cut before the character: $x"; done; [ "$(sed -n 's/^ROW-70[12] .*| *//p' "$T/list" | awk '{ print length($0) }' | sort -u)" = 138 ] && [ "$(sed -n 's/^checklist: \(zz*\)$/\1/p' "$T/list" | awk '{ print length($0) }' | sort -n | tr '\n' ' ')" = '187 188 ' ] || fail 'the cut'
cp "$T/inv" INVENTORY.md; cp "$T/gc" GRADING-CHECKLIST.md

# a later round: the changed test alone, and what changed in the documents
awk '/^ROW-1003 / { sub(/Thing 1003/, "Thing 1003, reworded") } { print }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; echo 'A new line of the design.' >> ARCHITECTURE.md
lens --brief final-review; last; [ "$(awk -F'\t' '$1 == "item" { print $2 }' "$B/held-1")" = ROW-1003 ] && grep -q '^Mode: delta, round 2' "$B/brief-1.md" && grep -q '^+A new line of the design' "$B/whole/changes.txt" || fail 'the later round'
# the second reader, where the machine has one
printf '#!/bin/sh\n' > "$T/bin/codex"; chmod +x "$T/bin/codex"; PATH="$T/bin:$PATH"; export PATH; sh "$CHECKS/lib/wsl.sh" reviewers record yes > /dev/null; lens --brief whole-set-review --round 2; last
grep -q 'codex exec .*-o .vid/reviews/whole-set-review-.*-codex.md' "$T/out" && grep -q -- '-codex.md	' .vid/readings/issued || fail 'no second reader'; cf=$(grep -- '-codex.md' .vid/readings/issued | cut -f1); asked requirements tests; reply; rm -f ".vid/reviews/${cf:?}"; upto tests; lens --ready tests; [ "$RC" = 0 ] || fail 'the second reader that died is waited for'
# outside an init
rm -rf .vid/readings .vid/metrics-events; lens --brief counterexample-lens --whole; [ "$RC" = 0 ] && [ "$(grep -c '^Read ' "$T/out")" -ge 4 ] || fail 'outside an init'
exit 0
