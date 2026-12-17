#!/bin/sh
# Purpose: selftest case — ViD's console posted beside its records (LIVE-PANELS §4), on fixtures/records.sh's project and the fake gh.
# With no GitHub mode and in GitHub manual a save asks, pushes and writes nothing of it. In GitHub auto a save that is accepted puts
# .vid/face/console.json, alone, in one commit with no parent by the records' author, on vid-state/console; a save with nothing changed, or
# only its times, pushes nothing; a console changed alone goes up at a save whose records are as saved; a branch that is gone, and a
# folder restored, post at the next save. Refused, stopped at its limit, or its head moved by another meanwhile, it is one line in
# .vid/console-post.failed, which the wait prints once and the local file's good writes leave, the save whole and its words the same, and it goes up at the next. Two saves from one head: the one whose records
# are refused posts no console; nor does one while the lock is another folder's. Over 3 MB each DevAgent's view is left out and its why
# says so, whatever its text holds, the rest as it is. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID VID_LOCK_COLD VID_NET_CONSOLE 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'for p in $(cat "$T/stalls" 2>/dev/null); do kill -9 "$p" 2>/dev/null || :; done; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-save-console: $*" >&2; cat "$T/out" >&2 2>/dev/null; cat .vid/console*.failed >&2 2>/dev/null; exit 1; }
PL=owner/code-spec; CB=vid-state/console; J=.vid/face/console.json; PF=.vid/console-post.failed; RG=$(command -v git)
con() { rr_head $PL $CB; }; posted() { git --git-dir="$(rr_at $PL)" show "refs/heads/$CB:console.json"; }
# a git that logs each call to GitHub, stalls the console's push when told ($T/stall), and runs $T/before once, before the push its first line names
mkdir "$T/sb"; cat > "$T/sb/git" <<SHIM
#!/bin/sh
case " \$* " in *vid-records.git*) ;; *' push '*|*' ls-remote '*) echo "\$*" >> "$T/glog"
  if [ -s "$T/before" ]; then case "\$*" in *":refs/heads/\$(head -n 1 "$T/before")") sed 1d "$T/before" > "$T/now.sh"; rm -f "$T/before"; sh "$T/now.sh" > "$T/now.out" 2>&1 < /dev/null ;; esac; fi
  case "\$*" in *push*:refs/heads/$CB) [ ! -f "$T/stall" ] || { echo \$\$ >> "$T/stalls"; exec sleep 60; } ;; esac ;; esac
exec "$RG" "\$@"
SHIM
chmod +x "$T/sb/git"; PATH=$T/sb:$PATH; export PATH
pushes() { grep -c "push.*:refs/heads/$CB\$" "$T/glog" || :; }
# sv <words> <n>: a save that goes well, its one line as ever, with n pushes of the console
sv() { : > "$T/glog"; G state-save; [ "$RC" = 0 ] || fail "$1: the save exited $RC"; [ "$(wc -l < "$T/out" | tr -d ' ')" = 1 ] && grep -qE "^ViD github: the records (are as saved|saved to $PL)\$" "$T/out" || fail "$1: the save says something else"
  [ "$(pushes)" = "$2" ] || fail "$1: $(pushes) pushes of the console, not $2"; }
same() { [ -n "$(con)" ] || fail "$1: no console on GitHub"; posted | cmp -s - $J || fail "$1: what is posted is not the folder's file"; [ "$(cut -d' ' -f1 .vid/console-at)" = "$(con)" ] || fail "$1: .vid/console-at does not name the commit posted"; [ ! -e .vid/console.failed ] && [ ! -e $PF ] || fail "$1: a failure is written"; }
# change <word>: the console alone, as a read of a DevAgent's view does; no record
change() { mkdir -p .vid/face/devagents; printf '{"format": 1, "written": "2026-12-16T10:00:00Z", "notes": {"saved": "2026-12-16T09:00:00Z", "behind": false, "why": ""}, "about": "%s"}\n' "$1" > .vid/face/devagents/core-a.json; }
mode() { printf 'setup-answered key=github-mode value="%s" words="so" at=2026-11-03T10:00:0%sZ\n' "$1" "$2" >> .vid/plan/setup; }

rr_project "$T/p"; sed '/key=github-mode /d' .vid/plan/setup > "$T/s"; cat "$T/s" > .vid/plan/setup
printf 'devagent: core-a | token: core-a | engineer: ben\n' >> .vid/tw/settings
none() { sv "$1" 0; [ -s "$T/glog" ] && ! grep -q "$CB" "$T/glog" && [ -z "$(con)" ] && [ ! -e .vid/console-at ] && [ ! -e .vid/console.failed ] && [ ! -e $PF ] || fail "$1: a save asks for or posts a console"; }
none 'no GitHub mode'
mode manual 1; none 'GitHub manual'; mkdir -p .vid/face; echo '{"format":1,"kind":"vid"}' > $J; printf 'x\n' > .vid/tell/ana.md; none 'GitHub manual, a console left from before'; rm -f $J
mode auto 2

# the rule: posted once the records are accepted, by their author, alone and with no parent; then not again
sv 'the first save' 1; same 'the first save'; grep -q '"kind":"vid"' $J || fail 'the file is not the console'
R=$(rr_at $PL); [ "$(git --git-dir="$R" rev-list --count "$(con)")" = 1 ] && [ "$(git --git-dir="$R" ls-tree -r --name-only "$(con)")" = console.json ] && [ "$(git --git-dir="$R" log -1 --format='%an %ae' "$(con)")" = "$(git --git-dir="$R" log -1 --format='%an %ae' "$(rr_head $PL)")" ] || fail 'the console is not one file in one commit with no parent, by the records'"'"' author'
[ "$(grep -c ls-remote "$T/glog")" = 1 ] && [ "$(grep -c push "$T/glog")" = 2 ] || fail "the save made other calls than one read and two pushes: $(cat "$T/glog")"
! git --git-dir="$R" ls-tree -r --name-only "$(rr_head $PL)" | grep -q console || fail 'the console or its note is among the records'
H=$(con); sv 'nothing changed' 0; [ "$(con)" = "$H" ] || fail 'nothing changed, and the console moved'
sed -e 's/^{"format":1,"kind":"vid","written":"[^"]*"/{"format":1,"kind":"vid","written":"2001-01-01T00:00:00Z"/' -e 's/"asOf":"[^"]*"/"asOf":"2001-01-01T00:00:00Z"/' $J > "$T/j"; ! cmp -s "$T/j" $J || fail 'the toy could not change the times'; cat "$T/j" > $J
sv 'only the times differ' 0; [ "$(con)" = "$H" ] && grep -q 2001 $J || fail 'only the times differ, and the console moved'
# the console alone changed, the records as saved
change one; K=$(rr_head $PL); sv 'the console alone changed' 1; same 'the console alone changed'; grep -q 'as saved' "$T/out" && [ "$(rr_head $PL)" = "$K" ] || fail 'the records moved with the console'; posted | grep -q '"about": "one"' || fail 'the change is not posted'
# the branch gone
git --git-dir="$R" update-ref -d refs/heads/$CB; sv 'the branch gone' 1; same 'the branch gone'; grep -q 'as saved' "$T/out" || fail 'the branch gone: the records were not as saved'

# refused: the save whole, one line; then, with nothing new, it goes up
bad() { [ "$(wc -l < $PF | tr -d ' ')" = 1 ] && grep -qE "^20[0-9-]*T[0-9:]*Z the console could not be posted to $PL: .*$2" $PF || fail "$1: $PF is not its one line"; [ "$(con)" = "$H" ] || fail "$1: the console moved"; }
# the wait writes the local file first, well, and still says the post that failed, once (with no DevAgent named, whose views it would go on reading)
wt() { cp .vid/tw/settings "$T/set"; grep -v '^devagent:' "$T/set" > .vid/tw/settings; VID_WAIT_MAX=1 VID_WAIT_TICK=1 sh "$CHECKS/round.sh" wait > "$T/out" 2>&1 || :; cat "$T/set" > .vid/tw/settings; [ "$(grep -c '^console failed — ' "$T/out" || :)" = "$2" ] && [ ! -e .vid/console.failed ] || fail "$1: the wait says it $(grep -c '^console failed — ' "$T/out" || :) times, not $2"; }
H=$(con); cp "$R/hooks/update" "$T/hook"; printf '#!/bin/sh\n[ "$1" != refs/heads/%s ] || { echo "not this branch" >&2; exit 1; }\n' $CB > "$R/hooks/update"; chmod +x "$R/hooks/update"
change two; printf 'two\n' > .vid/tell/ana.md; K=$(rr_head $PL); sv 'refused' 1; bad 'refused' 'not this branch'; [ "$(rr_head $PL)" != "$K" ] && [ "$(cat .vid/state-at)" = "$(rr_head $PL)" ] || fail 'a refused console kept the records back'
wt 'refused' 1; grep -qx "console failed — the console could not be posted to $PL: .*not this branch.*" "$T/out" || fail 'the wait does not say what failed'
# refused again: since when stands
sed 's/^[^ ]*/2001-01-01T00:00:00Z/' $PF > "$T/pf" && cat "$T/pf" > $PF; change 'two again'; sv 'refused again' 1; bad 'refused again' 'not this branch'; grep -q '^2001-' $PF || fail 'a second refusal says another time'
cat "$T/hook" > "$R/hooks/update"; sv 'after the refusal' 1; same 'after the refusal'; wt 'after the refusal' 0
# stopped at its limit, one try
H=$(con); change three; : > "$T/stall"; VID_NET_CONSOLE=2; export VID_NET_CONSOLE; sv 'stalled' 1; unset VID_NET_CONSOLE; rm -f "$T/stall"; bad 'stalled' 'gave no answer in 2 s'; for p in $(cat "$T/stalls"); do ! kill -0 "$p" 2>/dev/null || fail 'the stalled push was left running'; done
sv 'after the stall' 1; same 'after the stall'
# its head moved by another between the read and the push: the other's stands, and the next save goes on from there
O=$(g --git-dir="$R" commit-tree "$(git --git-dir="$R" rev-parse "refs/heads/$CB^{tree}")" -m other); printf '%s\n"%s" --git-dir="%s" update-ref refs/heads/%s %s\n' $CB "$RG" "$R" $CB "$O" > "$T/before"
change four; H=$O; sv 'its head moved' 1; bad 'its head moved' 'rejected'; sv 'after its head moved' 1; same 'after its head moved'

# two saves from one head: the second's read is made, the first saves, the second's records are refused, and its console with them
cp -Rp "$T/p" "$T/q"; printf 'of p\n' > .vid/tell/p.md; change 'of p'; cd "$T/q"; printf 'of q\n' > .vid/tell/q.md; change 'of q'
printf 'vid-state/records\ncd "%s" && sh "%s" state-save\n' "$T/p" "$CHECKS/github.sh" > "$T/before"; G state-save; [ "$RC" = 1 ] && grep -q 'could not be pushed' "$T/out" && grep -q 'saved to' "$T/now.out" || fail "the race was not one (exit $RC)"
posted | grep -q '"about": "of p"' || fail 'the save whose records were refused posted its console'
G state-save; [ "$RC" = 1 ] && grep -q 'nothing is saved over its records' "$T/out" && posted | grep -q '"about": "of p"' || fail 'a save refused for the head it knew posted its console'
# the lock another folder's
cd "$T/p"; same 'the first of the race'; CLAUDE_CODE_SESSION_ID=other sh "$CHECKS/github.sh" lock-take > /dev/null 2>&1 || fail 'the toy could not take the lock'; rm -f .vid/lock-session; change 'under another lock'; H=$(con)
G state-save; [ "$RC" = 1 ] && grep -q "the lock is other's" "$T/out" && [ "$(con)" = "$H" ] || fail 'a save refused for the lock posted its console'; rr_free $PL; rm -f .vid/lock-at
# a folder restored has no note of the last post, and posts at its next save
sv 'the lock freed' 1; mkdir "$T/e"; cd "$T/e"; G state-restore $PL; [ "$RC" = 0 ] && [ ! -e .vid/console-at ] || fail 'the restore failed, or brought .vid/console-at'; sv 'a folder restored' 1; same 'a folder restored'

# over 3 MB: the views left out, whatever their text holds; the rest, a byte for a byte
cd "$T/p"; G state-restore; printf 'devagent: "core" \\ b | token: core-b | engineer: ana\n' >> .vid/tw/settings
awk 'BEGIN { n = "a \\\"} ], \\\\"; s = "0123456789abcdef"; for (i = 0; i < 18; i++) s = s s; s = n s n; printf "{\"format\": 1, \"written\": \"2026-12-16T10:00:00Z\", \"notes\": {\"saved\": \"2026-12-16T09:00:00Z\", \"behind\": false, \"why\": \"\"}, \"about\": \"%s\", \"file\": {\"why\": \"\", \"devagents\": [{\"file\": {}}]}, \"cards\": [[], {}, \"\"]}\n", s }' > .vid/face/devagents/core-a.json
sv 'over 3 MB' 1; [ "$(wc -c < $J)" -gt 3145728 ] || fail "the toy is not over 3 MB: $(wc -c < $J)"; posted > "$T/j"; [ "$(wc -c < "$T/j")" -lt 1000000 ] || fail 'over 3 MB the views are posted'
grep -q '"name":"core-a","file":null,"why":"its own view is on GitHub","posted":"2026-12-16T09:00:00Z"' "$T/j" || fail "over 3 MB the view is not left out with its why: $(sed 's/.*"devagents":/"devagents":/' "$T/j" | cut -c1-600)"
grep -qF '"name":"\"core\" \\ b","file":null,"why":"ViD has not read the DevAgents' "$T/j" || fail "a DevAgent with no view lost its own why: $(sed 's/.*"devagents":/"devagents":/' "$T/j" | cut -c1-600)"
O=$(LC_ALL=C sed 's/,"devagents":.*//' $J | cksum); [ "$(sed 's/,"devagents":.*//' "$T/j" | cksum)" = "$O" ] && [ "$(tail -c 4 "$T/j")" = "$(tail -c 4 $J)" ] || fail 'over 3 MB something else changed'
if command -v jq > /dev/null 2>&1; then jq -S '.devagents |= map(if .file then .file = null | .why = "its own view is on GitHub" else . end)' $J > "$T/j1"; jq -S . "$T/j" | cmp -s - "$T/j1" || fail 'over 3 MB the file posted is not the folder'"'"'s less the views'; fi
[ "$(cut -d' ' -f1 .vid/console-at)" = "$(con)" ] || fail 'over 3 MB .vid/console-at does not name the commit posted'; sv 'over 3 MB, nothing changed' 0
echo 'state-save-console: ok'
