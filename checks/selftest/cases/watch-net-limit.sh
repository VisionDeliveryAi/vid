#!/bin/sh
# Purpose: selftest case — checks/watch.sh's calls to GitHub have a time limit (0.26.12.12.0, PH-1), on watch-cards' fixture
# (fixtures/watch-project.sh), with a stand-in git and gh first on PATH that stall on a named call when told, and log each. `views`, ViD's
# read of the DevAgents: its key's read of GitHub, the branches' list and a fetch stalled, in turn: it ends, `views unread — <why>` names
# the stop, every view and the last read stand as they were, no process is left, and the next views reads; a stalled gh call is
# made once, a stalled git one twice. `refresh`, an engineer's: a stalled list ends it, the last read kept, the next one reads. A
# stalled comment is made once only, its stop said before the refusal. Needs jq (skips without it). Env: CHECKS.
# selftest-reads: the files checks/watch.sh, checks/net.sh — the script it runs, and the file it loads
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER DM_NET DM_NET_MOVE DM_NET_LONG NET_L NET_R1 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-net-limit: needs jq'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); PS=''
# what the case started is stopped by its recorded pid alone, the stand-ins' stalls too
trap 'for p in $PS $(cat "$T/stalls" 2>/dev/null); do kill -9 "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
fail() { echo "watch-net-limit: $*" >&2; for f in out err; do echo "--- $f" >&2; sed -n 1,30p "$T/$f" >&2 2>/dev/null || true; done; exit 1; }
WS=$CHECKS/watch.sh
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME; wp_build
# the stand-ins: stall.<git-sub>, stall.<key|list|comment> hold a call; each network call in glog. The key's read is served as watch-views does
mkdir -p "$T/sb"
cat > "$T/sb/git" <<EOF
#!/bin/sh
s=''; x=''; for a in "\$@"; do if [ -n "\$x" ]; then x=''; continue; fi; case \$a in -C|-c) x=1 ;; -*) ;; *) s=\$a; break ;; esac; done
case \$s in ls-remote|fetch) echo "git \$s" >> "$T/glog"; [ ! -f "$T/stall.git-\$s" ] || { echo \$\$ >> "$T/stalls"; exec sleep 60; } ;; esac
exec "$T/bin/git" "\$@"
EOF
cat > "$T/sb/gh" <<EOF
#!/bin/sh
k=other; case "\$*" in *'sort=updated&direction=desc&per_page=1'*) k=key ;; *'issues?labels='*ticket*) k=list ;; 'issue comment '*) k=comment ;; esac; echo "gh \$k" >> "$T/glog"
[ ! -f "$T/stall.\$k" ] || { echo \$\$ >> "$T/stalls"; exec sleep 60; }
[ "\$k" != key ] || { cat "\$FAKEGH"/issues/*/updated "\$FAKEGH"/prs/*/updated 2>/dev/null | sort | tail -n 1; exit 0; }
exec "$T/bin/gh" "\$@"
EOF
chmod +x "$T/sb/git" "$T/sb/gh"; PATH=$T/sb:$PATH; export PATH
# the limits: long while GitHub answers, short only while a call stalls, so a busy machine stops no call that answers
lim() { VID_NET_SIGN=$1; VID_NET_GH=$1; DM_NET=$1; DM_NET_MOVE=$1; export VID_NET_SIGN VID_NET_GH DM_NET DM_NET_MOVE; }; lim 60
tm() { L=$1; F=$2; shift 2; s0=$(date +%s); ( cd "$F" && exec "$@" ) > "$T/out" 2> "$T/err" < /dev/null & P=$!; PS="$PS $P"; n=0
  while kill -0 "$P" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt $((L * 5)) ] || { kill -9 "$P" 2>/dev/null || true; fail "still waiting after $L s: $*"; }; sleep 0.2; done
  RC=0; wait "$P" || RC=$?; EL=$(($(date +%s) - s0)); }
cnt() { grep -c "^$1\$" "$T/glog" 2>/dev/null || true; }
st() { : > "$T/stall.$1"; : > "$T/glog"; : > "$T/stalls"; lim 3; }
go() { rm -f "$T"/stall.*; lim 60; for p in $(cat "$T/stalls"); do ! kill -0 "$p" 2>/dev/null || fail "($S) a stalled process was left running: $p"; done; }
V=$T/p/.vid/face/devagents; mkdir -p "$V"; printf 'repo: owner/code\n' > "$V/watch-note.txt"
tm 90 "$V" sh "$WS" views; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" || fail "the first views ($RC)"
k=0; keep() { rm -rf "$T/v0"; cp -R "$V" "$T/v0"; k=$((k + 1)); wp_comment 12 dev-bot "2026-11-20T1$k:00:00Z" "Question: S1.2 — the question $k?"; echo "2026-11-20T1$k:00:00Z" > "$T/gh/issues/12/updated"; }
same() { for f in s.json t.json; do cmp -s "$T/v0/$f" "$V/$f" || fail "($S) the stopped read changed the view $f"; done; diff -r "$T/v0/.vid-watch/read" "$V/.vid-watch/read" > /dev/null || fail "($S) the stopped read changed the last read"; [ ! -d "$V/.vid-watch/views.lock" ] || fail "($S) the lock was left"; }
# vs <what stalls> <its words> <tries>
vs() { S="views, $1"; [ "$1" != git-fetch ] || wp_head 11 2026-11-20T09:00:00Z 'one more' > /dev/null; keep; [ "$1" != git-fetch ] || WP_RDATE=2026-11-20T09:00:00Z wp_report pr-11-bbbbbbbbbbbb report.txt 'by: TM'
  st "$1"; tm 40 "$V" sh "$WS" views; go; [ "$RC" = 1 ] && [ "$EL" -le 25 ] || fail "($S) exit $RC in $EL s"
  grep -q "^views unread — .*: $2" "$T/out" && grep -q "$2" "$V/why" || fail "($S) the stop is not named: $2"; grep -qF "ViD watch: $2" "$T/err" || fail "($S) standard error lacks the stop"
  [ "$(cnt "$3")" = "$4" ] || fail "($S) $(cnt "$3") tries, not $4"; same
  tm 90 "$V" sh "$WS" views; [ "$RC" = 0 ] && grep -q '^views 2 as of ' "$T/out" && [ ! -f "$V/why" ] || fail "($S) the next views did not read ($RC)"; }
vs key 'gh api gave no answer in 3 s: given up' 'gh key' 1
vs list 'gh api gave no answer in 3 s: given up' 'gh list' 1
vs git-ls-remote 'git ls-remote gave no answer in 3 s, twice: given up' 'git ls-remote' 2
vs git-fetch 'git fetch gave no answer in 3 s, twice: given up' 'git fetch' 2
# an engineer's own watch: its refresh, and a post
S='refresh'; wp_note ana-eng s; tm 90 "$T/w" env FAKE_GH_LOGIN=ana-eng sh "$WS" refresh; [ "$RC" = 0 ] || fail "($S) the first refresh ($RC)"; cp -R "$T/w/.vid-watch/read" "$T/r0"
st list; tm 40 "$T/w" env FAKE_GH_LOGIN=ana-eng sh "$WS" refresh; go; [ "$RC" = 1 ] && [ "$EL" -le 20 ] || fail "($S) exit $RC in $EL s"
grep -qF 'GitHub could not be read (the tickets): gh api gave no answer in 3 s: given up — the last read is kept' "$T/err" || fail "($S) the refusal does not name the stop"; diff -r "$T/r0" "$T/w/.vid-watch/read" > /dev/null || fail "($S) the last read was not kept"
tm 90 "$T/w" env FAKE_GH_LOGIN=ana-eng sh "$WS" refresh; [ "$RC" = 0 ] || fail "($S) the next refresh ($RC)"
S='a post'; st comment; tm 60 "$T/w" env FAKE_GH_LOGIN=ana-eng VID_NET_SIGN=60 sh "$WS" post checked D-001 fine 'read'; go; [ "$RC" = 1 ] && [ "$(cnt 'gh comment')" = 1 ] || fail "($S) exit $RC, $(cnt 'gh comment') tries"
[ "$(grep -c 'gave no answer' "$T/err")" = 1 ] && grep -qF 'ViD watch: gh issue comment gave no answer in 3 s: not tried again, as it may have been posted' "$T/err" && tail -n 1 "$T/err" | grep -q 'the check could not be posted' || fail "($S) the stop and the refusal are not both said, once"
echo 'watch-net-limit: ok'
