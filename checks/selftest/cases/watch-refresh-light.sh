#!/bin/sh
# Purpose: selftest case — LIVE-PANELS §5, the engineer's refresh reads again only what changed, on watch-cards' fixture, in GitHub auto and in GitHub
# manual. With nothing changed: no issue's comments and no pull request's commits asked again, and no report parsed. After a comment, a new
# head, a report's new commit and a new report: the changed ones' alone. Each such read is the whole read's, byte for byte: a second watch folder
# of the same note, with nothing read kept, gives the same records and the same cards but for their times. Once 24 hours passed, every comment again,
# 200 issues a read.
# The calls are counted from the stand-ins' logs. Needs jq (skips without it). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-refresh-light: needs jq'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-refresh-light: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,20p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; . "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
# for the spread read alone: while $T/many stands, 220 tickets more in the list, 301 to 520, with no comment
mv "$T/bin/gh" "$T/bin/gh.fake"; cat > "$T/bin/gh" <<E
#!/bin/sh
case "\$*" in *issues/[345][0-9][0-9]/comments*) printf 'gh %s\\n' "\$2" >> "$T/gh/log"; exit 0 ;;
  *'issues?labels='*ticket*) [ ! -f "$T/many" ] || { "$T/bin/gh.fake" "\$@" && cat "$T/many"; exit; } ;; esac
exec "$T/bin/gh.fake" "\$@"
E
chmod +x "$T/bin/gh"
rf() { if [ "$1" = "$T/w" ]; then rm -rf "$T/pre"; mkdir "$T/pre"; cp "$T/w/.vid-watch/sigs" "$T/pre/" 2>/dev/null || true; fi; GL=$(wc -l < "$T/gh/log"); GT=$(wc -l < "$T/gitlog"); ( cd "$1" && FAKE_GH_LOGIN=ana-eng sh "$WS" refresh ) > "$T/out" 2>&1 < /dev/null || fail "($M) refresh failed"
  sed -n "$((GL + 1)),\$p" "$T/gh/log" > "$T/ghnew"; sed -n "$((GT + 1)),\$p" "$T/gitlog" > "$T/gitnew"; }
coms() { grep -o 'repos/owner/code/issues/[0-9]*/comments' "$T/ghnew" | sed 's/[^0-9]//g' | sort -un | paste -sd ' ' -; }
prs() { sed -n 's/^gh pr view \([0-9]*\) .*commits.*/\1/p' "$T/ghnew" | sort -un | paste -sd ' ' -; }
reps() { grep ' show refs/heads/vid-results/' "$T/gitnew" | sed 's#.*vid-results/\([^:]*\):.*#\1#' | sort -u | paste -sd ' ' -; }
# same: a folder with nothing read kept (but the cards' signs of the build before, which say what is new) reads all of it; its records and its cards are the light read's
same() { rm -rf "$T/w2"; wp_note ana-eng s "$T/w2"; cp -R "$T/pre" "$T/w2/.vid-watch"; L=$(coms); rf "$T/w2"; ALL=$(coms); [ "$(printf '%s\n' "$ALL" | wc -w)" -gt 8 ] || fail "($M, $1) the whole read asked only for the comments of $ALL"
  for f in tickets prs comments reports rtimes notes spec board watch upd; do if [ ! -f "$T/w2/.vid-watch/read/$f" ] && [ ! -f "$T/w/.vid-watch/read/$f" ]; then continue; fi
    cmp -s "$T/w/.vid-watch/read/$f" "$T/w2/.vid-watch/read/$f" || { diff "$T/w/.vid-watch/read/$f" "$T/w2/.vid-watch/read/$f" | head -n 10 >&2; fail "($M, $1) the light read's $f is not the whole read's"; }; done
  for w in w w2; do jq -S 'del(.written, .cardsDir)' "$T/$w/.vid-watch/console.json" > "$T/$w.j"; done
  cmp -s "$T/w.j" "$T/w2.j" || { diff "$T/w.j" "$T/w2.j" | head -n 10 >&2; fail "($M, $1) the light read's cards are not the whole read's"; }; }
for M in auto manual; do
  sed "s/^mode: .*/mode: $M/" "$T/gh/issues/2/body" > "$T/b2"; cp "$T/b2" "$T/gh/issues/2/body"; rm -rf "$T/w"; wp_note ana-eng s
  rf "$T/w"; [ -n "$(coms)" ] && [ -n "$(prs)" ] && [ -n "$(reps)" ] || fail "($M) the first read asked for nothing: comments '$(coms)', commits '$(prs)', reports '$(reps)'"
  [ "$(jq -r .mode "$T/w/.vid-watch/console.json")" = "$M" ] || fail "($M) the console is not of that mode"
  rf "$T/w"; [ -z "$(coms)" ] && [ -z "$(prs)" ] || fail "($M) with nothing changed, the comments of '$(coms)' and the commits of '$(prs)' were asked again"
  [ -z "$(reps)" ] || fail "($M) with nothing changed, the reports $(reps) were parsed again"; same 'nothing changed'
  # a comment on #12, a new head of #11, one report's new commit and a new report
  [ "$M" = auto ] && k=1 || k=2
  wp_comment 12 dev-bot "2026-11-2$k""T10:00:00Z" "Question: S1.2 — may a shared list be shared again, time $k?
BU asked; default: no"; echo "2026-11-2$k""T10:00:00Z" > "$T/gh/issues/12/updated"
  H=$(wp_head 11 "2026-11-2$k""T11:00:00Z" "more, time $k"); echo "2026-11-2$k""T11:00:00Z" > "$T/gh/prs/11/updated"; HS=$(printf '%s' "$H" | cut -c1-12)
  WP_RDATE="2026-11-2$k""T12:00:00Z"; wp_report red-10-1 results.txt "by: TM
rows: ROW-3 ROW-4
note: time $k"; wp_report "pr-11-$HS-1" results.txt "by: TM
commit: $H"
  rf "$T/w"; [ "$(coms)" = '11 12' ] && [ "$(prs)" = 11 ] || fail "($M) not the changed ones' alone: the comments of '$(coms)', the commits of '$(prs)'"
  [ "$(reps)" = "pr-11-$HS-1 red-10-1" ] || fail "($M) not the changed reports alone: '$(reps)'"; same 'four changes'
  # 24 hours after the last whole read
  echo $(($(date +%s) - 86401)) > "$T/w/.vid-watch/read/cfull"; rf "$T/w"; [ "$(coms)" = "$ALL" ] || fail "($M) 24 hours after the whole read, the comments of '$(coms)', not of every one: '$ALL'"; same 'the 24 hours'
  # past 200 issues the 24 hours' read is spread: 200 a read, by number, each once, and then none is owed
  if [ "$M" = auto ]; then awk 'BEGIN { for (i = 301; i <= 520; i++) print i "\tclosed\tdev-bot\tvid:ticket\tissue\t2026-11-10T09:00:00Z\tone of many\tone of many" }' > "$T/many"
    rf "$T/w"; echo $(($(date +%s) - 86401)) > "$T/w/.vid-watch/read/cfull"; rf "$T/w"; A1=$(coms); rf "$T/w"; A2=$(coms); rf "$T/w"; [ -z "$(coms)" ] || fail "($M) after the spread read, the comments of '$(coms)' are still owed"
    [ "$(printf '%s\n' "$A1" | wc -w | tr -d ' ')" = 200 ] && [ "$A1 $A2" = "$(echo $ALL $(awk 'BEGIN { for (i = 301; i <= 520; i++) print i }'))" ] || fail "($M) the 24 hours' read was not spread, 200 a read, each once: '$A1' then '$A2'"
    rm -f "$T/many"; fi
done
echo 'watch-refresh-light: ok'
