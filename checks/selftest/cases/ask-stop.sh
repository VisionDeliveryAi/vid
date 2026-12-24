#!/bin/sh
# Purpose: selftest case — a `take` cut off after each of its parts, then called again (docs/specs/THREE-LAYERS-2-SPEC.md, R6): one draft in the end, of the writer's text, the tree as HEAD holds it. Killed as it starts each program of its own:
# change.sh moved, change.sh forward, the count, land.sh draft before it made the draft, land.sh draft after it, and with the files laid. What was laid is put back by the list, and a file somebody changed since is left as it
# is. In GitHub auto, with a row and its place. Any other call on the request puts the tree back too. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-stop: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
as_toy auto; mkdir -p "$T0/ck"; for f in "$CHECKS"/*; do [ "${f##*/}" = selftest ] || cp -R "$f" "$T0/ck/"; done; D=.vid/decide/drafts
# stub <script> <where>: that script of the copy kills its caller, before or after its work, when the words of its call match $T0/when
for s in change inventory land; do mv "$T0/ck/$s.sh" "$T0/ck/$s.real.sh"; cat > "$T0/ck/$s.sh" <<S
#!/bin/sh
HERE=\$(cd "\$(dirname "\$0")" && pwd)
if [ -f "$T0/when" ]; then read -r w s c < "$T0/when"; if [ "\$s" = $s ] && [ "\${1:-}" = "\$c" ] && ps -o command= -p \$PPID | grep -q 'ask\.sh'; then rm "$T0/when"; [ "\$w" = before ] || sh "\$HERE/$s.real.sh" "\$@" > /dev/null 2>&1; kill -9 \$PPID; exit 9; fi; fi
exec sh "\$HERE/$s.real.sh" "\$@"
S
done
CUT() { echo "$1" > "$T0/when"; shift; RC=0; sh "$T0/ck/ask.sh" "$@" > "$T/out" 2> "$T/err" || RC=$?; [ ! -f "$T0/when" ] || fail 'the call was not cut off'; [ "$RC" != 0 ] || fail 'the cut call ended well'; }; AS2() { RC=0; sh "$T0/ck/ask.sh" "$@" > "$T/out" 2> "$T/err" || RC=$?; }
as_open add 'own:4' 'own:4'; as_does "ch_new; ch_row 'with no sign-in' 'at once, with no sign-in'" '/vid add: a test'; ch_plan "$NR"; printf 'none\n' > "$T/rd"; n0=$(as_n); H0=$(git rev-parse HEAD)
for c in 'before change moved' 'after change moved' 'before change forward' 'after change forward' 'after inventory impact'; do CUT "$c" take "$K"; [ "$(as_n)" = "$n0" ] || fail "a draft after: $c"; done
AS2 take "$K"; [ "$RC" = 4 ] || fail "no place asked after the cuts (exit $RC)"; CUT 'after change forward' take "$K" --plan "$T/blk"; AS2 take "$K" --plan "$T/blk"; [ "$RC" = 3 ] || fail "no reading asked (exit $RC)"; AS2 reviewed "$K" "$T/rd"; [ "$RC" = 0 ] || fail 'read'
CUT 'before land draft' take "$K"; [ -f .vid/tw/asks/laid ] && [ -n "$(git status --porcelain)" ] || fail 'the case laid nothing'; AS2 take "$K"; [ "$RC" = 0 ] && [ "$(as_n)" = $((n0 + 1)) ] || fail "after a cut with the files laid (exit $RC)"; as_clean 'a take'; N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out")
[ "$(cat "$D/$N/base")" = "$H0" ] && grep -q '^ROW-007 .*at once, with no sign-in' "$D/$N/files/INVENTORY.md" && grep -q "^$NR " "$D/$N/files/INVENTORY.md" && grep -q "$NR" "$D/$N/plan" || fail 'the draft is not the writer'"'"'s, whole'
# cut right after land.sh made the draft: that one is this request's, not a second
AS2 here "$K"; echo 99 > "$D/$N/replaced"; as_open fix 'own:5'; as_does "ch_row 'the unsubscribe page' 'the page to unsubscribe'" "$W"; n0=$(as_n); CUT 'after land draft' take "$K"; [ "$(as_n)" = $((n0 + 1)) ] || fail 'the case made no draft'; AS2 take "$K"; [ "$RC" = 0 ] && [ "$(as_n)" = $((n0 + 1)) ] && [ "$(as_st "$K")" = draft ] || fail "a second draft, or none (exit $RC)"; as_clean 'a take after its draft'
# the same where that draft replaces a stale one: a list between the two does not end the request, whose newest draft it does not know yet
O=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); echo 'stale: HEAD moved' > "$D/$O/state"; n0=$(as_n); CUT 'after land draft' take "$K"; [ -f "$D/$O/replaced" ] || fail 'the case replaced no draft'; AS2 list; [ "$(as_st "$K")" = draft ] && [ -d ".vid/tw/asks/$K/draft" ] || fail 'a list ends a request whose draft was made again'
AS2 take "$K"; N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); [ "$RC" = 0 ] && [ "$N" != "$O" ] && [ "$(cat "$D/$O/replaced")" = "$N" ] && [ "$(as_n)" = $((n0 + 1)) ] && [ "$(as_st "$K")" = draft ] || fail "drafted again twice, or not (exit $RC)"; as_clean 'a take after its second draft'
# a file changed by somebody since the cut is left as it is, and said; another call puts the rest back
AS2 here "$K"; as_open fix 'own:6'; as_does "ch_row 'opens the unsubscribe' 'shows the unsubscribe'; printf -- '- **D-970** one | why: z | enforced: convention\n' >> DECISIONS.md" "$W"; CUT 'before land draft' take "$K"; echo '- a line of somebody' >> DECISIONS.md; cp DECISIONS.md "$T/dec"; AS2 take "$K"; [ "$RC" = 1 ] && grep -q 'not committed: DECISIONS.md' "$T/err" && cmp -s DECISIONS.md "$T/dec" && ! git status --porcelain | grep -q INVENTORY || fail "somebody's text was put back, or the rest was not (exit $RC)"
git checkout -q -- DECISIONS.md; CUT 'before land draft' take "$K"; AS2 again "$K" 'and more'; [ "$RC" = 0 ] || fail 'again after a cut'; as_clean 'again'
