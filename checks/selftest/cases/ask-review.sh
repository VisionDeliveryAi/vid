#!/bin/sh
# Purpose: selftest case — when a request's draft is read by a fresh agent before it is one of the project's (docs/specs/THREE-LAYERS-2-SPEC.md, R6, part 5), in GitHub auto. Neither reason: not read. Another tool wrote it: the whole. The spec
# moved since: the whole, with what moved. New rows placed: each row's step, by its writer's reviewer never asked. Both: one reading, each reason a line. What was read is not read again, but what moved or was placed anew since is.
# A finding on a step is the planner's, a place asked again with why, the whole staying read; any other goes back to the writer; a file out of form changes nothing. No draft is made before the reading. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-review: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
as_toy auto; D=.vid/decide/drafts; TR() { sed 's/^\(step [^ ]* [^ ]*\) [0-9a-f]\{8\}$/\1/' ".vid/tw/asks/$K/to-read"; }; n0=$(as_n); none_() { [ "$(as_n)" = "$n0" ] || fail "a draft before its reading: $1"; }
due() { [ "$RC" = 3 ] && [ "$(cat "$T/out")" = "ask-review $K .vid/tw/asks/$K" ] && [ "$(as_st "$K")" = review ] || fail "not to be read: $1 (exit $RC)"; none_ "$1"; as_clean "$1"; }; ok_() { [ "$RC" = 0 ] && [ "$(as_n)" = $((n0 + 1)) ] || fail "not drafted: $1 (exit $RC)"; n0=$(as_n); }
row7() { as_does "ch_row '$1' '$2'" "$W"; }; rdg() { printf '%s\n' "$1" > "$T/rd"; AS reviewed "$K" "$T/rd"; }
as_open fix a; row7 'with no sign-in' 'at once, with no sign-in'; AS take "$K"; ok_ 'neither reason'; AS here "$K"
# another tool
as_noset; echo 'spec-writer: command: some-tool' >> .vid/tw/settings; as_open fix b; row7 'the unsubscribe page' 'the page to unsubscribe'; AS take "$K"; due 'another tool'; [ "$(TR)" = 'whole: another tool wrote it' ] || fail 'the reason of another tool'
AS take "$K"; due 'taken again unread'; for x in 'looks good' 'none
finding ROW-007 | no' 'finding ROW-007'; do rdg "$x"; [ "$RC" = 1 ] && [ "$(as_st "$K")" = review ] || fail "a file out of form: $x (exit $RC)"; done; rdg 'finding ROW-007 | it says two things; of the page'; [ "$RC" = 1 ] && grep -q "^ask-back $K — a reading of it found: ROW-007 | it says two things" "$T/out" && [ "$(as_st "$K")" = back ] || fail "a finding does not go back (exit $RC)"; none_ 'a finding'
AS again "$K" 'one thing'; as_folder; row7 'the unsubscribe page' 'the page to unsubscribe'; AS take "$K"; due 'written again'; rdg none; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'read'; AS list; grep -qx "ask-ready $K" "$T/out" || fail 'read, and not said to be taken'; AS take "$K"; ok_ 'another tool, read'; AS here "$K"; as_noset; echo 'spec-writer: helper' >> .vid/tw/settings
# the spec moved
as_open fix c; row7 'opens the unsubscribe' 'shows the unsubscribe'; printf -- '- **D-951** green | why: z, ROW-007 | enforced: convention | origin: vid\n' >> DECISIONS.md; ch_quick d; AS take "$K"; due 'the spec moved'; TR | grep -q '^whole: the spec moved: .*D-951' && ! TR | grep -q 'another tool' || fail "what moved: $(TR)"; rdg none; AS take "$K"; ok_ 'moved, read'
# and moved again since its reading: only the new
AS here "$K"; as_open fix e; row7 'opens the unsubscribe' 'brings the unsubscribe'; printf -- '- **D-952** blue | why: z, ROW-007 | enforced: convention | origin: vid\n' >> DECISIONS.md; ch_quick d; AS take "$K"; due 'moved'; rdg none; printf -- '- **D-953** red | why: z, ROW-007 | enforced: convention | origin: vid\n' >> DECISIONS.md; ch_quick d; AS take "$K"; due 'moved after its reading'; TR | grep -q D-953 && ! TR | grep -q D-952 || fail "read again: $(TR)"; rdg none; AS take "$K"; ok_ 'moved twice'; AS here "$K"
# rows placed, alone; then with another tool, and a finding of the step
as_open add f; as_does ch_new '/vid add: a test'; ch_plan "$NR"; S=$(awk -v i="$NR" '/^[ ]*step / && index($0, i) { print $2; exit }' "$T/blk"); AS take "$K"; [ "$RC" = 4 ] || fail "no place asked (exit $RC)"; none_ 'a place'; AS take "$K" --plan "$T/blk"; due 'rows placed'; [ "$(TR)" = "step $NR $S" ] || fail "the step's reading: $(TR)"
rdg "finding $NR | that step has no page yet"; [ "$RC" = 4 ] && [ "$(cat "$T/out")" = "ask-place $K $NR — that step has no page yet" ] && [ "$(as_st "$K")" = place ] || fail "a step's finding is not the planner's (exit $RC)"; AS list; grep -qx "ask-place $K $NR — that step has no page yet" "$T/out" || fail 'its place is not asked for again'
AS take "$K"; [ "$RC" = 4 ] || fail 'the block found wrong is used'; AS take "$K" --plan "$T/blk"; due 'placed anew'; rdg none
sed "/^[ ]*step $S /s/ name: / name: now /" "$T/blk" > "$T/blk2"; ! cmp -s "$T/blk" "$T/blk2" || fail 'the case changed no step'; AS take "$K" --plan "$T/blk2"; due 'its step written anew'; rdg none; AS take "$K"; ok_ 'its step read'; AS here "$K"
as_noset; echo 'spec-writer: command: some-tool' >> .vid/tw/settings; as_open add g; as_does ch_new '/vid add: a test'; ch_plan "$NR"; AS take "$K" --plan "$T/blk"; due 'both'; [ "$(TR | wc -l | tr -d ' ')" = 2 ] && TR | grep -qx "step $NR $S" && TR | grep -q '^whole: another tool' || fail "both reasons: $(TR)"
rdg "finding $NR | step: no page yet"; [ "$RC" = 4 ] && grep -qx "ask-place $K $NR — no page yet" "$T/out" || fail "a step's finding among the whole's (exit $RC)"; AS take "$K" --plan "$T/blk"; due 'the step alone, the whole read'; [ "$(TR)" = "step $NR $S" ] || fail "the whole is read twice: $(TR)"; rdg none; AS take "$K"; ok_ 'both'
