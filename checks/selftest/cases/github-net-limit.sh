#!/bin/sh
# Purpose: selftest case — ViD's own calls to GitHub have a time limit (0.26.12.12.0, PH-1): checks/github.sh with checks/net.sh, on the GitHub
# manual toy, with a stand-in git and gh first on PATH that stall on a named call when told, and log each. In GitHub auto and in GitHub
# manual: each of the lock's calls (the push, ls-remote, the fetch) and the sign-in (gh auth status, gh repo view) stalled: the renewal ends
# within its limit, one try of it, its stop said on standard error before the refusal it made before, no process left; the lock's take and
# free the same; with every call stalled the renewal ends within its time; a save of the records with its push stalled is two tries, then
# refused; the next call, GitHub answering, goes on. A report fetch and an export's push stalled; a stalled comment and a stalled close run
# once only; a stand-in that ignores TERM, under github.sh's newline IFS, is killed; state-restore is limited though its folder holds no
# RUN-STATE yet. With no `mode: tickets` (local develop), and in any share-* call, nothing is limited: a share's call past the limit goes on;
# `copy set` and `share-login` pass their sign-in check with gh there, and without it refuse in the same words as ever. Where devagent/ is here,
# checks/net.sh is devagent/net.sh byte for byte. Env: CHECKS.
# selftest-reads: the files checks/github.sh, checks/net.sh, devagent/net.sh — the script it runs, and the two copies it compares
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID DM_NET DM_NET_MOVE DM_NET_LONG NET_L NET_R1 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); PS=''
# what the case started is stopped by its recorded pid alone, the stand-ins' stalls too
trap 'for p in $PS $(cat "$T/stalls" 2>/dev/null); do kill -9 "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/share-toy.sh"
fail() { echo "github-net-limit: $*" >&2; for f in out err; do echo "--- $f" >&2; cat "$T/$f" >&2 2>/dev/null || true; done; exit 1; }
GS=$CHECKS/github.sh; RG=$(command -v git); VID_NET_WAIT=0; export VID_NET_WAIT
mn_project "$T/p" > /dev/null 2>&1; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
gh repo create owner/vid-state --private > /dev/null; CLAUDE_CODE_SESSION_ID=nl-a; export CLAUDE_CODE_SESSION_ID
# the stand-ins: stall.<git-sub|gh-kind> holds stall (a sleep) or deaf (TERM ignored, a new sleep after each); each network call in glog
mkdir -p "$T/sb"
cat > "$T/sb/stall" <<EOF
#!/bin/sh
echo \$\$ >> "$T/stalls"
[ "\$1" = deaf ] || exec sleep 60
trap '' TERM; n=0; while [ "\$n" -lt 60 ]; do sleep 1; n=\$((n + 1)); done
EOF
cat > "$T/sb/git" <<EOF
#!/bin/sh
s=''; x=''; for a in "\$@"; do if [ -n "\$x" ]; then x=''; continue; fi; case \$a in -C|-c) x=1 ;; -*) ;; *) s=\$a; break ;; esac; done
case "\$s \$*" in push*vid-records.git*) ;; ls-remote*|fetch*|push*) echo "git \$s" >> "$T/glog"; [ ! -f "$T/stall.git-\$s" ] || exec sh "$T/sb/stall" "\$(cat "$T/stall.git-\$s")" ;; esac
exec "$RG" "\$@"
EOF
cat > "$T/sb/gh" <<EOF
#!/bin/sh
case \${1:-} in api) k=api ;; *) k="\${1:-}-\${2:-}" ;; esac; echo "gh \$k" >> "$T/glog"
[ ! -f "$T/stall.gh-\$k" ] || exec sh "$T/sb/stall" "\$(cat "$T/stall.gh-\$k")"
exec "$T/bin/gh" "\$@"
EOF
chmod +x "$T/sb/git" "$T/sb/gh"; PATH=$T/sb:$PATH; export PATH
# lim <seconds>: every limit; long while GitHub answers, short only while a call stalls (st, go), so a busy machine stops no call that answers
lim() { VID_NET_LOCK=$1; VID_NET_SIGN=$1; VID_NET_GH=$1; DM_NET=$1; DM_NET_MOVE=$1; export VID_NET_LOCK VID_NET_SIGN VID_NET_GH DM_NET DM_NET_MOVE; }; lim 60
# tm <seconds> <command…>: the command in the background, out and err kept, stopped by its pid past the seconds (a failure); EL its seconds
tm() { L=$1; shift; s0=$(date +%s); "$@" > "$T/out" 2> "$T/err" & P=$!; PS="$PS $P"; n=0
  while kill -0 "$P" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt $((L * 5)) ] || { kill -9 "$P" 2>/dev/null || true; fail "still waiting after $L s: $*"; }; sleep 0.2; done
  RC=0; wait "$P" || RC=$?; EL=$(($(date +%s) - s0)); }
cnt() { grep -c "^$1\$" "$T/glog" 2>/dev/null || true; }
st() { for k in "$@"; do echo "${HOW:-stall}" > "$T/stall.$k"; done; : > "$T/glog"; : > "$T/stalls"; lim 3; }
go() { rm -f "$T"/stall.*; lim 60; }
# said <the stop> <the refusal>: both on standard error, the stop first; no stalled process left
said() { a=$(grep -nF -- "$1" "$T/err" | head -n 1 | cut -d: -f1); b=$(grep -nF -- "$2" "$T/err" | tail -n 1 | cut -d: -f1); [ -n "$a" ] || fail "($S) stderr lacks: $1"; [ -n "$b" ] || fail "($S) stderr lacks: $2"
  [ "$a" -lt "$b" ] || fail "($S) the stop is not said before the refusal"; left; }
left() { for p in $(cat "$T/stalls"); do ! kill -0 "$p" 2>/dev/null || fail "($S) a stalled process was left running: $p"; done; }
NA='gave no answer in 3 s: given up'
for M in auto manual; do
  grep -v '^setup-answered key=github-mode ' .vid/plan/setup > "$T/su" || true; cat "$T/su" > .vid/plan/setup; printf 'setup-answered key=github-mode value="%s" words="so" at=2026-11-03T09:00:00Z\n' "$M" >> .vid/plan/setup
  S="$M, no stall"; tm 60 sh "$GS" lock-take; [ "$RC" = 0 ] || fail "($S) the lock was not taken ($RC)"
  # the lock this folder pushed last, its one push stalled: a read, one more push, a read, and refused: the lock is still this session's
  S="$M, push"; st git-push; tm 30 sh "$GS" lock-renew; go; [ "$RC" = 1 ] && [ "$EL" -le 20 ] || fail "($S) lock-renew ($RC) in $EL s"
  said "ViD github: git push $NA" 'refused — the lock could not be renewed'; [ "$(cnt 'git push')" = 2 ] || fail "($S) $(cnt 'git push') pushes, not 2"
  S="$M, ls-remote"; rm -f .vid/lock-at; st git-ls-remote; tm 30 sh "$GS" lock-renew; go; [ "$RC" = 1 ] && [ "$EL" -le 20 ] || fail "($S) lock-renew ($RC) in $EL s"
  said "ViD github: git ls-remote $NA" 'refused — the lock could not be read'; [ "$(cnt 'git ls-remote')" = 1 ] || fail "($S) $(cnt 'git ls-remote') tries, not 1"
  S="$M, fetch"; rm -f .vid/lock-at; st git-fetch; tm 30 sh "$GS" lock-renew; go; [ "$RC" = 1 ] && [ "$EL" -le 20 ] || fail "($S) lock-renew ($RC) in $EL s"
  said "ViD github: git fetch $NA" 'refused — the lock could not be read'; [ "$(cnt 'git fetch')" = 1 ] || fail "($S) $(cnt 'git fetch') tries, not 1"
  S="$M, sign-in"; st gh-auth-status; tm 30 sh "$GS" lock-renew; go; [ "$RC" = 1 ] && [ "$EL" -le 20 ] || fail "($S) lock-renew ($RC) in $EL s"
  said "ViD github: gh auth status $NA" 'refused — gh auth status failed'; [ "$(cnt 'gh auth-status')" = 1 ] || fail "($S) $(cnt 'gh auth-status') tries of the sign-in after a stop, not 1"
  S="$M, repo view"; st gh-repo-view; tm 30 sh "$GS" lock-renew; go; [ "$RC" = 1 ] && [ "$EL" -le 20 ] || fail "($S) lock-renew ($RC) in $EL s"
  said "ViD github: gh repo view $NA" 'refused — no access to owner/vid-state'
  # the wait's renewal, every call stalled: the push, the read, the sign-in asked once after them; within 60 s a call, here 3
  S="$M, everything, --wait"; tm 60 sh "$GS" lock-take; [ "$RC" = 0 ] || fail "($S) the lock was not taken again ($RC)"
  st git-push git-ls-remote git-fetch gh-auth-status gh-repo-view gh-api; tm 40 sh "$GS" lock-renew --wait; go; [ "$RC" = 1 ] && [ "$EL" -le 25 ] || fail "($S) lock-renew ($RC) in $EL s"
  said "ViD github: git push $NA" 'refused — the lock could not be read'; [ "$(grep -c . "$T/glog")" -le 9 ] || fail "($S) $(grep -c . "$T/glog") calls, more than 9"
  S="$M, take and free"; st git-push; tm 30 sh "$GS" lock-free; [ "$RC" = 1 ] || fail "($S) lock-free passed with its push stalled"; said "ViD github: git push $NA" 'refused — the lock could not be freed'
  tm 30 sh "$GS" lock-take; go; [ "$RC" = 1 ] || fail "($S) lock-take passed with its push stalled"; said "ViD github: git push $NA" 'refused — another session took the lock'
  # a save's push: two tries, then today's refusal; then, GitHub answering, the save and the renewal go on
  S="$M, state-save"; st git-push; tm 40 sh "$GS" state-save; go; [ "$RC" = 1 ] && [ "$EL" -le 25 ] || fail "($S) state-save ($RC) in $EL s"
  said 'ViD github: git push gave no answer in 3 s; trying once more' 'refused — the records could not be pushed to owner/vid-state'; said 'ViD github: git push gave no answer in 3 s, twice: given up' 'refused — the records could not be pushed'
  [ "$(cnt 'git push')" = 2 ] || fail "($S) $(cnt 'git push') pushes, not 2"
  S="$M, GitHub back"; echo "one more, $M" >> .vid/metrics-events; tm 60 sh "$GS" state-save; [ "$RC" = 0 ] || fail "($S) state-save ($RC)"; tm 60 sh "$GS" lock-renew; [ "$RC" = 0 ] || fail "($S) lock-renew ($RC)"; ! grep -q 'gave no answer' "$T/err" || fail "($S) a call was stopped"
done
# a stand-in that ignores TERM, under github.sh's IFS of a newline alone: killed, not waited for
S='TERM ignored'; rm -f .vid/lock-at; HOW=deaf; st git-ls-remote; tm 30 sh "$GS" lock-renew; go; HOW=''; [ "$RC" = 1 ] && [ "$EL" -le 20 ] || fail "($S) lock-renew ($RC) in $EL s"
said "ViD github: git ls-remote $NA" 'refused — the lock could not be read'
# GitHub auto again: a report fetch, an export's push, the posts
grep -v '^setup-answered key=github-mode ' .vid/plan/setup > "$T/su" || true; cat "$T/su" > .vid/plan/setup; printf 'setup-answered key=github-mode value="auto" words="so" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup
( cd "$T/dev" && g checkout -q --orphan vid-results/pr-1-aaaaaaaaaaaa && mkdir -p pr-1-aaaaaaaaaaaa && echo 'by: TM' > pr-1-aaaaaaaaaaaa/report.txt && g add pr-1-aaaaaaaaaaaa && g commit -qm report && "$RG" push -q origin HEAD && g checkout -q main ) > /dev/null 2>&1
S='report fetch'; st git-fetch; tm 40 sh "$GS" results-fetch; go; [ "$RC" = 1 ] && [ "$EL" -le 25 ] || fail "($S) results-fetch ($RC) in $EL s"
said 'ViD github: git fetch gave no answer in 3 s, twice: given up' 'could not be fetched into .vid/code'
S='export'; st git-push; tm 40 sh "$GS" spec-export; go; [ "$RC" = 1 ] && [ "$EL" -le 25 ] || fail "($S) spec-export ($RC) in $EL s"; said 'ViD github: git push gave no answer in 3 s, twice: given up' 'refused — the export could not be pushed'
N=$(gh_issue 'A ticket'); echo a word > "$T/body"
S='a comment'; st gh-issue-comment; tm 30 sh "$GS" comment "$N" --body-file "$T/body"; go; [ "$RC" = 1 ] && [ "$(cnt 'gh issue-comment')" = 1 ] || fail "($S) exit $RC, $(cnt 'gh issue-comment') tries"
said 'ViD github: gh issue comment gave no answer in 3 s: not tried again, as it may have been posted' "refused — the comment on #$N could not be posted"
S='a close'; st gh-issue-close; tm 30 sh "$GS" close "$N"; go; [ "$RC" = 1 ] && [ "$(cnt 'gh issue-close')" = 1 ] || fail "($S) exit $RC, $(cnt 'gh issue-close') tries"; said "ViD github: gh issue close $NA" 'refused — '
# state-restore in an empty folder: no RUN-STATE there yet, and limited
S='restore'; mkdir "$T/r"; cd "$T/r"; st git-ls-remote; tm 40 sh "$GS" state-restore owner/vid-state; go; [ "$RC" = 1 ] && [ "$EL" -le 25 ] || fail "($S) state-restore ($RC) in $EL s"
said 'ViD github: git ls-remote gave no answer in 3 s, twice: given up' "refused — the saved records' head could not be read"
# local develop: nothing limited. A repository with no ticket mode: copy set passes its sign-in, its push past the limit goes on
S='local copy'; mkdir "$T/l"; cd "$T/l"; "$RG" init -q; "$RG" config user.email vid@selftest; "$RG" config user.name vid; printf '.vid/\n' > .gitignore; mkdir .vid; echo 'run: waiting' > .vid/RUN-STATE.md; echo one > PRD.md; g add -A; g commit -qm one
# $T/np: every program of this machine's but gh
mkdir -p "$T/np"; ln -s "$RG" "$T/np/git"; for d in /usr/bin /bin /usr/sbin /sbin; do for f in "$d"/*; do b=${f##*/}; case $b in git|gh) continue ;; esac; [ -e "$T/np/$b" ] || ln -s "$f" "$T/np/$b"; done; done
NG="gh is not found on this machine's PATH: install it, or put it on PATH; signing in is not the problem"
RC=0; PATH=$T/np sh "$GS" copy set owner/l-copy --words yes > "$T/out" 2> "$T/err" || RC=$?; [ "$RC" = 1 ] && grep -qF "$NG" "$T/err" || fail "($S) without gh: exit $RC"
tm 60 sh "$GS" copy set owner/l-copy --words yes; [ "$RC" = 0 ] || fail "($S) copy set with gh there ($RC)"
echo two >> PRD.md; g commit -qam two
# slow: each network call answers after 5 s, past the limit of 1
cat > "$T/sb/git" <<EOF
#!/bin/sh
[ ! -f "$T/slow" ] || case " \$* " in *' push '*|*' fetch '*|*' ls-remote '*) sleep 5; echo git >> "$T/glog" ;; esac
exec "$RG" "\$@"
EOF
lim 1; : > "$T/glog"; : > "$T/slow"; tm 60 sh "$GS" copy push; [ "$RC" = 0 ] && grep -q 'is up to date' "$T/out" && [ -s "$T/glog" ] || fail "($S) a push of local develop's past the limit was not left to go on ($RC)"; rm -f "$T/slow"
# a share's calls, in a project in ticket mode too
S='share'; mv "$T/sb/gh" "$T/gh.sb"; sh_toy "$T/s"; mkdir -p .vid; echo 'mode: tickets' > .vid/RUN-STATE.md; cp "$T/s/bin/gh" "$T/s/bin/gh.real"
printf '#!/bin/sh\n[ "${1:-}" != api ] || sleep 5\nexec "%s" "$@"\n' "$T/s/bin/gh.real" > "$T/s/bin/gh"; chmod +x "$T/s/bin/gh"
tm 60 sh "$GS" share-login; [ "$RC" = 0 ] && grep -q quill-tester "$T/out" && ! grep -q 'gave no answer' "$T/err" || fail "($S) share-login's call past the limit ($RC)"
[ "$EL" -ge 5 ] || fail "($S) the slow call was not made ($EL s)"
printf '#!/bin/sh\n[ "${1:-}" != auth ] || [ -f "%s" ] || { : > "%s"; exit 124; }\nexec "%s" "$@"\n' "$T/once" "$T/once" "$T/s/bin/gh.real" > "$T/s/bin/gh"
tm 60 sh "$GS" share-login; [ "$RC" = 0 ] && [ -f "$T/once" ] || fail "($S) a sign-in check of exit 124 that no limit of ViD's stopped was not tried again, as ever ($RC)"
RC=0; PATH=$T/np sh "$GS" share-login > "$T/out" 2> "$T/err" || RC=$?; [ "$RC" = 1 ] && grep -qF 'ViD share: no GitHub login, the login check fails: the bundle stays a file you can send by hand' "$T/err" || fail "($S) without gh: exit $RC"
# the two copies
S='the copies'; [ -f "$CHECKS/net.sh" ] || fail 'there is no checks/net.sh'
if [ -d "$CHECKS/../devagent" ]; then cmp -s "$CHECKS/net.sh" "$CHECKS/../devagent/net.sh" || fail 'checks/net.sh is not devagent/net.sh byte for byte'; fi
echo 'github-net-limit: ok'
