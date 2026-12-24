#!/bin/sh
# Purpose: selftest case — a request's draft brought in (docs/specs/THREE-LAYERS-2-SPEC.md, R6), in both GitHub modes, real git on disk. Nothing moved: one draft of the project's with the request's keys, the
# writer's why and review, the tree as HEAD holds it, asked or landed as any draft. A decision landed meanwhile stays, and the change is read and drafted on it. Both changed the same words: `ask-back` with the
# place, nothing drafted. A number taken meanwhile: renumbered. New rows in GitHub auto: `ask-place`, exit 4, then drafted with the block, and asked again when a block is refused; in GitHub manual never. A limit
# of a problem with no test, no new row: PLAN.md's line is asked, and lands in the draft. A technical design taken in from a committed record. Refused, nothing changed: a landing that runs, a file
# not committed, a draft with a file no change may hold, a link in it, a base that is no commit here. A stale draft is made again from the kept text, the old one replaced. Env: CHECKS.
# selftest-limit: 1800 s — its drafts in both modes
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-take: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
D=.vid/decide/drafts; dn() { sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out" | head -n 1; }; good() { [ "$RC" = 0 ] && N=$(dn) && [ -n "$N" ] && [ "$(as_st "$K")" = draft ] || fail "$MODE: $1 (exit $RC)"; as_clean "$1"; }
rd_() { [ "$RC" = 3 ] && grep -qx "ask-review $K .vid/tw/asks/$K" "$T/out" || fail "$MODE: $1: no reading asked (exit $RC)"; AS reviewed "$K" "$T/rv"; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail "$MODE: $1: read with no finding"; as_clean "$1"; }
row7() { as_does "ch_row '$1' '$2'" "$W"; }
# lands <plan body or ''>: the tree's change made the project's own, as its owner's yes does
lands() { sh "$CHECKS/land.sh" draft --review "$T/rv" --why "$W" ${1:+--plan "$1"} > "$T/out" 2>&1 && x=$(dn) && sh "$CHECKS/queue.sh" ask draft "$x" >> "$T/out" 2>&1 && sh "$CHECKS/queue.sh" answer "draft:$x" yes 'yes' >> "$T/out" 2>&1 && git diff --quiet HEAD || fail "$MODE: the case landed nothing"; }
for m in auto manual; do as_toy $m
  # nothing moved; what is refused before anything is done
  as_open fix 'own:4' 'own:4,OQ-9'; row7 'with no sign-in' 'at once, with no sign-in'; H0=$(git rev-parse HEAD); n0=$(as_n); echo x >> NOTES.md; AS take 1; [ "$RC" = 1 ] && grep -q 'not committed: NOTES.md' "$T/err" && [ "$(as_st 1)" = out ] || fail "$m: a file not committed (exit $RC)"; git checkout -q -- NOTES.md 2>/dev/null || rm NOTES.md
  mkdir -p .vid/landing; AS take 1; [ "$RC" = 1 ] && [ "$(as_st 1)" = out ] && [ "$(as_n)" = "$n0" ] || fail "$m: while a landing runs (exit $RC)"; rm -rf .vid/landing; AS take 1; good 'nothing moved'
  printf 'own:4\nOQ-9\n' | cmp -s - "$D/$N/for" && cmp -s "$T/rv" "$D/$N/review" && [ "$(cat "$D/$N/why")" = "$W" ] && [ "$(cat "$D/$N/base")" = "$H0" ] && grep -q '^ROW-007 .*at once, with no sign-in' "$D/$N/files/INVENTORY.md" && [ "$(as_n)" = $((n0 + 1)) ] || fail "$m: the draft is not the writer's"
  AS take 1; [ "$RC" = 0 ] && [ "$(dn)" = "$N" ] && [ "$(as_n)" = $((n0 + 1)) ] || fail "$m: taken twice"
  # HEAD moves under it: stale, taken again from the kept text, read for what moved; the decision stays; then it lands and the request is over
  printf -- '- **D-950** the footer is at the foot | why: z | enforced: convention\n' >> DECISIONS.md; ch_quick 'a decision'; echo 'stale: HEAD moved' > "$D/$N/state"; AS list; grep -qx "ask-stale 1 $N" "$T/out" || fail "$m: a stale draft is not named"; O=$N; AS take 1; rd_ 'a decision landed'; AS take 1; good 'after a decision'
  [ "$N" != "$O" ] && [ "$(cat "$D/$O/replaced")" = "$N" ] && [ "$(cat "$D/$N/base")" = "$(git rev-parse HEAD)" ] && { [ ! -f "$D/$N/files/DECISIONS.md" ] || grep -q D-950 "$D/$N/files/DECISIONS.md"; } || fail "$m: the decision is lost, or the old draft stands"
  sh "$CHECKS/queue.sh" ask draft "$N" > "$T/out" 2>&1 || fail "$m: it was not asked"; sh "$CHECKS/queue.sh" answer "draft:$N" yes 'yes, at once' > "$T/out" 2>&1 || fail "$m: it did not land"; grep -q '^ROW-007 .*at once, with no sign-in' INVENTORY.md && grep -q D-950 DECISIONS.md || fail "$m: the landing"; AS list; [ ! -s "$T/out" ] && [ "$(as_st 1)" = 'done' ] && [ ! -d "$F" ] && [ ! -d .vid/tw/asks/1/draft ] || fail "$m: landed, and not over"
  # both changed the same words
  as_open fix 'own:5'; row7 'opens the unsubscribe' 'shows the unsubscribe'; ch_row 'opens the unsubscribe' 'brings the unsubscribe'; lands ''; n0=$(as_n); AS take "$K"; [ "$RC" = 1 ] && grep -q "^ask-back $K — .*both changed the same words: .*INVENTORY.md" "$T/out" && [ "$(as_st "$K")" = back ] && [ "$(as_n)" = "$n0" ] || fail "$m: the same words (exit $RC)"; as_clean 'the same words'
  # a new row, its number taken meanwhile
  AS here "$K"; as_open add 'own:6'; as_does ch_new '/vid add: one more test'; N1=$NR; ch_new; Y=''; [ $m = manual ] || { ch_plan "$NR"; Y=$T/b1; sed '1d;$d' "$T/blk" > "$Y"; }; lands "$Y"; grep -q "^$NR " INVENTORY.md || fail "$m: the case landed no row"; N2=$(printf 'ROW-%03d' $(($(echo "$N1" | sed 's/^ROW-0*//') + 1)))
  AS take "$K"; if [ $m = auto ]; then [ "$RC" = 4 ] && [ "$(cat "$T/out")" = "ask-place $K $N2" ] && [ "$(as_st "$K")" = place ] || fail "auto: no place asked (exit $RC)"; ch_plan "$N2"; sed "s/$N2/ROW-999/" "$T/blk" > "$T/bad"; AS take "$K" --plan "$T/blk"; fi
  rd_ 'a number taken'; AS take "$K"; good 'renumbered'; grep -q "^$N1 " "$D/$N/files/INVENTORY.md" && grep -q "^$N2 " "$D/$N/files/INVENTORY.md" || fail "$m: a row is lost"; [ $m = manual ] || { [ -s "$D/$N/plan" ] && grep -q "$N2" "$D/$N/plan"; } || fail 'auto: drafted with no place'; [ $m = auto ] || [ ! -e "$D/$N/plan" ] || fail 'manual: a place'
  AS here "$K"; echo 99 > "$D/$N/replaced"
  # what a draft may not hold
  for x in "echo x > .vid/decide/drafts/\$DN/files/README.md" "ln -s /etc/hosts .vid/decide/drafts/\$DN/files/NOTES.md" "echo 0123456789abcdef0123456789abcdef01234567 > .vid/decide/drafts/\$DN/base" "rm .vid/decide/drafts/\$DN/review" "echo PLAN.md > .vid/decide/drafts/\$DN/deleted"; do as_open fix "x: $x"; row7 'the unsubscribe page' 'the page to unsubscribe'; DN=$(sed 's/draft //' "$F/.vid/asked/answer"); (cd "$F" && eval "$x"); n0=$(as_n)
    AS take "$K"; [ "$RC" = 1 ] && grep -q "^ask-back $K — " "$T/out" && [ "$(as_n)" = "$n0" ] && [ ! -d ".vid/tw/asks/$K/draft" ] || fail "$m: taken: $x (exit $RC)"; as_clean "$x"; AS here "$K"; done
  # a technical design taken in, its record committed first
  printf 'proposals/S02-1.md: one table -> D-960\n' > "$T/map"; mkdir -p proposals; printf '# How it is stored\n\none table.\n' > proposals/S02-1.md; git add proposals; git commit -qm 'the design'; as_open incorporate 'own:7' 'own:7' 'record: proposals/S02-1.md'; [ -f "$F/proposals/S02-1.md" ] || fail "$m: the record is not in the folder"; as_does "printf -- '- **D-960** one table (source: proposals/S02-1.md) | why: simple | enforced: convention\n' >> DECISIONS.md" '/vid incorporate: proposals/S02-1.md' "$T/rv" "$T/map"; AS take "$K"; good 'a design taken in'; cmp -s "$T/map" "$D/$N/map" || fail "$m: its map is lost"; grep -q D-960 "$D/$N/files/DECISIONS.md" || fail "$m: the design's decision"
  [ $m = auto ] || { AS take "$K" --plan "$T/rv"; [ "$RC" = 1 ] || fail 'manual: a place was taken'; }
done
# GitHub auto: a problem with no test, its limit in PLAN.md and no new row; a block that does not hold is asked again
cd "$T0/auto/toy"; T=$T0/auto; P=$PWD; MODE=auto; AS here "$K"; echo 99 > "$D/$(ls $D | sort -n | tail -n 1)/replaced"; as_open fix 'the limit' 'unmet:P-1'; row7 'the unsubscribe page' 'the page to unsubscribe'; AS take "$K"; [ "$RC" = 4 ] && [ "$(cat "$T/out")" = "ask-place $K P-1" ] || fail "auto: a limit's line is not asked for (exit $RC)"; { cat PLAN.md; echo; echo 'P-1 is a known limit.'; } > "$T/pm"; AS take "$K" --plan-md "$T/pm"; good 'a limit'; cmp -s "$T/pm" "$D/$N/files/PLAN.md" || fail 'the limit'"'"'s line is not in the draft'
as_open add 'own:8'; as_does ch_new '/vid add: another'; AS take "$K" --plan "$T/bad"; [ "$RC" = 3 ] && AS reviewed "$K" "$T/rv"; AS take "$K"; [ "$RC" = 4 ] && grep -q "^ask-place $K $NR — " "$T/out" && [ ! -e ".vid/tw/asks/$K/place/plan" ] || fail "a block that does not hold is not asked again (exit $RC)"; as_clean 'a bad block'; ch_plan "$NR"; AS take "$K" --plan "$T/blk"; rd_ 'a new block'; AS take "$K"; good 'the block mended'
