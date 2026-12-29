#!/bin/sh
# Purpose: selftest case — a dropped engine leaves the closes that are out (AUTO-START R10; results.sh declare --engines, close.sh engines), on the writer's toy, GitHub auto then manual. A part of two
# engines keeps the other; a part of dropped engines alone goes, in ViD's `ask` and the issue's text alike, and a part lost twice takes its question with it; one whose report is in stays, and the close
# passes on the rest; a late report of a dropped part, red, changes nothing. GitHub failing before the edit, or after it with its answer lost: ask and text are the same again at the next `owed`.
# A dropped first engine changes nothing, and the call says so; no engine dropped, or a line a report declared: nothing at GitHub. A stage's full run as a step's; a closed issue is left alone.
# In GitHub manual the owner's word changes the issue and nothing else is written. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"; . "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "close-drop-engine: $*" >&2; cat "$T/out" "$K/ask" "$B" >&2 2>/dev/null; exit 1; }; K=x; B=x
de() { sh "$RS" declare --engines "$1" --words 'the owner said so' > "$T/out" 2>&1 || fail "declare $1 failed"; }
# same: the p2 lines of the ask and of the issue's text are one; p2 <line of the parts of phase 2, `c1 beta;…`>
p2() { _a=$(awk -F'\t' '$1 == "chunk" && $2 ~ /^p2/ { printf "%s %s;", substr($2, 3), $3 }' "$K/ask"); _b=$(sed -n 's/^- chunk p2\(c[0-9]*\), \([^:]*\): .*/\1 \2;/p' "$B" | tr -d '\n'); [ "$_a" = "$1" ] && [ "$_b" = "$1" ] || fail "$2: the ask has '$_a', the issue '$_b', not '$1'"; }
p1() { [ "$(grep -c '^- chunk p1c' "$B")" = "$1" ] && [ "$(grep -c '^chunk	p1c' "$K/ask")" = "$1" ] || fail 'a part of phase 1 changed'; }
wr() { wc -l < "$T/gh/writes" | tr -d ' '; }
# the fake gh, its edits of an issue failing: before (nothing written) or after (written, its answer lost), as $T/ef says
gh_edits() { mkdir -p "$T/bin1"; printf '#!/bin/sh\nif [ "$1 $2" = "issue edit" ] && [ -f %s ]; then case $(cat %s) in after) %s "$@" > /dev/null ;; esac; echo "gh: no answer" >&2; exit 1; fi\nexec %s "$@"\n' "'$T/ef'" "'$T/ef'" "'$(command -v gh)'" "'$(command -v gh)'" > "$T/bin1/gh"; chmod +x "$T/bin1/gh"; PATH=$T/bin1:$PATH; export PATH; }
# S01's one ticket: three rows in two parts, engines alpha, beta and gamma
one() { tw_toy "$1"; mkdir -p "$T/r"; sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p .vid/round .vid/decide .vid/tw/out; X=$(git --git-dir="$T/code.git" rev-parse main); printf 'close-chunk-minutes: 1\nclose-wait-minutes: 0\n' >> .vid/tw/settings
  tk 1 skeleton S01 ROW-003,ROW-004,ROW-001; echo 2 > .vid/decide/merged-prs; printf '2\t1\t%s\t%s\n' "$X" "$X" > .vid/decide/merges; tw_hand 'engines alpha beta gamma'; cs ask S01; N=$(sed -n 's/^asked \([0-9]*\) close.*/\1/p' "$T/out"); K=.vid/decide/close/S01/1; B=$T/gh/issues/$N/body; p2 'c1 beta gamma;c2 beta gamma;' 'the scene'; }
one "$T/a"; gh_edits; w=$(wr); de 'alpha beta gamma delta'; p2 'c1 beta gamma;c2 beta gamma;' 'an engine added'; [ "$(wr)" = "$w" ] || fail 'no engine dropped, and something was written'
# GitHub fails before the edit, twice, then answers
cp "$K/ask" "$T/a0"; cp "$B" "$T/b0"; echo before > "$T/ef"; de 'alpha beta'; cp .vid/tw/handed "$T/h1"; ok "^close S01 #$N: not changed yet, .* the next round tries again$"; cmp -s "$K/ask" "$T/a0" && cmp -s "$B" "$T/b0" || fail 'one of the two changed though GitHub failed'
cs owed; cmp -s "$K/ask" "$T/a0" || fail 'the ask changed though GitHub failed again'; rm "$T/ef"; tw_hand 'engines alpha'; cs owed; p2 'c1 beta;c2 beta;' 'the next round, a report having named other engines since'; cat "$T/h1" > .vid/tw/handed; p1 2; [ ! -f "$K/drop" ] || fail 'a plan was left'
sed 's/^\(- chunk p2c[12], beta\):/\1 gamma:/' "$B" | cmp -s - "$T/b0" || fail 'something else of the text changed'
# the first engine dropped: nothing changes
w=$(wr); de beta; p2 'c1 beta;c2 beta;' 'the first engine dropped'; p1 2; ok "^close S01 #$N: alpha, its first engine, stays in it"; [ "$(wr)" = "$w" ] || fail 'the first engine dropped, and something was written'; de 'alpha beta'
# p2c1's report in; p2c2 lost twice, a question; then beta dropped, the edit made and its answer lost
gh issue comment "$N" -R $R --body 'vid: started' > /dev/null; rq p1c1-1 "$X" alpha ROW-003=pass ROW-004=pass; rq p1c2-1 "$X" alpha ROW-001=pass; rq p2c1-1 "$X" beta ROW-003=pass ROW-004=pass; for i in 1 2; do fetch; cs decide S01; done; ok '^close-lost S01 p2c2$'; Q1=$(qn 'chunk p2c2, lost twice'); [ -n "$Q1" ] || fail 'the scene: no question'
cp "$K/ask" "$T/a0"; echo after > "$T/ef"; de alpha; ok 'not changed yet'; cmp -s "$K/ask" "$T/a0" || fail 'the ask changed with the answer lost'; ! grep -q 'p2c2' "$B" || fail 'the scene: the edit did not land'
rq p2c2-1 "$X" beta ROW-001=fail:broke; fetch; cs decide S01; ! grep -q p2c2 "$T/out" || fail 'a late report was read while the change waits for GitHub'; rm "$T/ef"; cs owed; p2 'c1 beta;' 'the edit landed, its answer lost, and a late report since'; p1 2; ! grep -q p2c2 "$K/items" || fail 'the lost part is still an item'; [ -z "$(qn 'chunk p2c2, lost twice')" ] || fail 'its question still stands'
cs decide S01; ok '^closed S01$'; ! grep -q p2c2 "$T/out" || fail 'a late report of a dropped part was read'; w=$(wr); cp "$B" "$T/b0"; de 'alpha beta'; de alpha; cmp -s "$B" "$T/b0" && [ "$(wr)" = "$w" ] || fail 'a close that is over was touched'; ct_posts auto
# a part lost twice that keeps an engine: asked for once more, its question gone
rm -rf "$T/gh" "$T/code.git" "$T/spec.git" "$T/dev"; one "$T/b"; gh issue comment "$N" -R $R --body 'vid: started' > /dev/null; rq p1c1-1 "$X" alpha ROW-003=pass ROW-004=pass; rq p1c2-1 "$X" alpha ROW-001=pass; rq p2c1-1 "$X" 'beta' ROW-003=pass ROW-004=pass
for i in 1 2; do fetch; cs decide S01; done; ok '^close-lost S01 p2c2$'; [ -n "$(qn 'chunk p2c2, lost twice')" ] || fail 'the scene: no question'; de 'alpha beta'; grep -q "^- chunk p2c2, beta: " "$B" || fail 'the lost part keeps its dropped engine'; fetch; cs decide S01; ok '^close-again S01 p2c2$'; [ -z "$(qn 'chunk p2c2, lost twice')" ] || fail 'the question of a part asked again stands'
# a stage's full run; its issue closed by hand
rm -rf "$T/gh" "$T/code.git" "$T/spec.git" "$T/dev"; cl_toy; B=$T/gh/issues/$N/body; p2 'c1 beta;' 'the scene, a full run'; cp "$K/ask" "$T/a0"; cp "$B" "$T/b0"; gh issue close "$N" -R $R > /dev/null; de alpha; cmp -s "$K/ask" "$T/a0" && cmp -s "$B" "$T/b0" || fail 'a closed issue was edited'
gh issue reopen "$N" -R $R > /dev/null; de alpha; ok "^close stage-1 #$N: changed"; p2 '' 'a full run'; grep -q '^- chunk p1cx, alpha: ' "$B" || fail 'the rest part left'
# GitHub manual
rm -rf "$T/gh" "$T/code.git" "$T/spec.git" "$T/dev"; one "$T/m"; printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; w=$(wr); de 'alpha beta'; p2 'c1 beta;c2 beta;' 'GitHub manual'; [ "$(wr)" = $((w + 1)) ] || fail 'more was written than the one text'; cs owed; [ "$(wr)" = $((w + 1)) ] || fail 'something was written with no word of the owner'
exit 0
