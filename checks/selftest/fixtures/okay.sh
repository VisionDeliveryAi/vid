# Purpose: selftest fixture — a staging okay and what ViD says on it (the DevAgent communication design §5), sourced once $T is made
# (Env: CHECKS, T, fail()); it sources task.sh (te_toy, tell.sh's and the tasks' helpers) and results-reports.sh.
# ok_plant <stage>: that stage's candidate 1 planted at the code's main, its full run passed: K its folder, X its commit. ok_okay <stage>: its
#   staging okay posted by close.sh, its number in O
# dep <n> <k> <report.txt's lines after by: and commit:> [<staging.txt>]: deploy report k of okay <n> pushed, every staging duty done (DU other duties' lines, CH a change.txt); no comment is
#   made on the issue. ST a staging.txt whose real check 1 is done with REAL's words, when set
# cs <close.sh argument>…: its output in $T/out, its exit in RC; fet: the reports fetched and the round's read made again; ok, no <pattern>
# ok_real: a ticket of stage 1's holds one `finding: real` line, so its okay lists real check 1
# ok_cl: instead, closes.sh's stage 1 with its full run passed (K, X), ViD's lock taken; proved <n>: the one unnamed DevAgent shown to read messages, by a note on
#   open issue <n>, taken. mt <task's issue> [<pull request>]: its merge on record, at a new main commit. tn <folder>: the task issue its tooling fault made
# dec [<stage>]: the reports fetched and that stage decided. quiet <n> <minutes>: the round's read shows issue <n> last moved that long ago
# tkn <n>: DevAgent's `DM: taken`, of the newest message on issue <n>, and its `vid: reported` when one was asked for, the read made again
# ok_prod <stage>: that stage's candidate K planted closed, its staging run, rehearsal and the rehearsal's run passed, the owner's yes on record, and its production okay posted by close.sh: P its number, D2 its
#   folder. dp2 <k> <report.txt's lines>: production deploy report k of P pushed. reh <stage>: a rehearsal asked now and passed, and a yes for it, planted at K. st2: stage 2's one step merged, its candidate 1 named, its full run passed: K2
# mtu <task's issue>: its fix's pull request merged on GitHub with no decision of ViD's; keep, back_: the whole toy kept, and put back as kept
# unsaid <minutes>: every report the round keeps as pushed and not said was first seen that long ago
# dmn <n>: what DevAgent's own loop (dm.sh next, as it stands) says of issue <n>; `-` where devagent/ is absent. dmis <n> <word>: it is that word
. "$CHECKS/selftest/fixtures/task.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
CS=$CHECKS/close.sh; TAB=$(printf '\t')
cs() { RC=0; sh "$CS" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
fet() { sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1; sh "$CHECKS/github.sh" round-read > .vid/round/read 2> /dev/null; }
ok_plant() { mkdir -p "$T/r"; X=$(git --git-dir="$T/code.git" rev-parse main); K=.vid/decide/stage/$1/1; mkdir -p "$K"; printf 'issue\t900\ncommit\t%s\nasked\t2026-11-09T11:00:00Z\n' "$X" > "$K/ask"; echo "$X" > "$K/commit"
  : > "$K/named"; : > "$K/passed"; : > "$K/done"; tw_hand "candidate $1 | stand-in: RM at $(printf %.12s "$X") candidate 1"; }
ok_okay() { cs okay --stage "$1"; ok "^asked [0-9]* okay stage-$1\$"; O=$(sed -n "s/^asked \\([0-9]*\\) okay stage-$1\$/\\1/p" "$T/out"); }
DUT=$(for d in log-in environments outside-services sending-domain deploy-notes captures; do printf '%s: done — on the host\n' "$d"; done)
ST='staging: http://127.0.0.1:5001
signin: subscriber http://127.0.0.1:5001/signin
differs: none
seed: synthetic
stays: up'
dep() { Q=deploy-$1-$2; rm -rf "$T/r/$Q"; rr_put "$Q" report.txt "$(printf 'by: DP\ncommit: %s\ndecisions: none\n%s' "$X" "$3")"; rr_put "$Q" deploy.xml "$(rr_cases build=pass)"; [ -z "${4:-}" ] || { rr_put "$Q" staging.txt "$4"; rr_put "$Q" duties.txt "${DU:-$DUT}"; }
  [ -z "${CH:-}" ] || rr_put "$Q" change.txt "$CH"; rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$Q" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$Q"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$Q"; }
unsaid() { [ ! -f .vid/round/unsaid ] || { awk -F'\t' -v OFS='\t' -v s=$(($(date +%s) - $1 * 60)) '{ $3 = s; print }' .vid/round/unsaid > "$T/us"; cat "$T/us" > .vid/round/unsaid; }; }
dmn() { [ -d "$CHECKS/../devagent" ] || { echo -; return 0; }; mkdir -p "$T/dmw/tickets"; printf 'repo: owner/code\nlabels-prefix: %s\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$PX" "$T/dmw" > "$T/dmw/dm-note.txt"
  DM_WORK=$T/dmw sh "$CHECKS/../devagent/dev-manager/dm.sh" next 2> "$T/dme" | sed -n "s/^\\([a-z]*\\) $1\$/\\1/p"; }
dmis() { _d=$(dmn "$1"); [ "$_d" = - ] || [ "$_d" = "$2" ] || { cat "$T/dme" > "$T/out" 2> /dev/null; fail "DevAgent's loop says '$_d' of #$1, not $2${3:+ ($3)}"; }; }
ok_cl() { HOME=$T/home; export HOME; mkdir -p "$HOME"; . "$CHECKS/selftest/fixtures/closes.sh"; cl_toy; TL=$CHECKS/tell.sh; LG=.vid/tell/log; PX=''; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'; cl_c3; G=$T/gh
  ST="$ST
seam: SEAM-001 real
seam: SEAM-002 real"; }
proved() { words 'The staging site may be used.'; tl_ok post "$1" note --file "$T/w"; say "$1" "DM: taken \"$(last "$1" | sed -n 1p)\""; fet; tl_ok read; }
mt() { ( cd "$T/dev" && git -c user.name=a -c user.email=a@b commit -q --allow-empty -m "task $1" && git push -q origin main ); MC=$(git --git-dir="$T/code.git" rev-parse main); echo "${2:-9$1}" >> .vid/decide/merged-prs; printf '%s\t%s\t%s\t%s\n' "${2:-9$1}" "$1" "$MC" "$MC" >> .vid/decide/merges; tw_close "$1"; fet; }
tn() { sed -n 's/^t[0-9]* #//p' "$1/task" 2> /dev/null || :; }
dec() { fet; cs decide --stage "${1:-1}"; [ "$RC" = 0 ] || fail "decide exited $RC"; }
quiet() { awk -F'\t' -v OFS='\t' -v n="$1" -v u="$(ago "$2")" '$1 == "issue" && $2 == n { $5 = u } { print }' .vid/round/read > "$T/rq"; cat "$T/rq" > .vid/round/read; }
tkn() { last "$1" > "$T/tkn"; _h=$(sed -n 1p "$T/tkn"); say "$1" "DM: taken \"$_h\""; ! grep -q '^> vid: reported ' "$T/tkn" || { say "$1" "$(sed -n 's/^> \(vid: reported .*\)/\1/p' "$T/tkn")"; say "$1" "DM: done \"$_h\""; }; fet; [ ! -s .vid/tell/log ] || tl_ok read; }
ok_real() { mkdir -p .vid/results; echo 'finding: real — the sign-in page answers on the hosted site' > .vid/results/pr-21-0123456789ab.txt; }
yes_() { printf '%s\tproduction:%s:%s:%s\tyes\tdeploy it\towner\tapproved\n' "$4" "$1" "$2" "$3" >> .vid/decide/queue/answers; }
ok_prod() { mkdir -p "$K/d1" "$K/cs" "$K/rh" "$K/cr" .vid/decide/queue; : > "$K/d1/passed"; : > "$K/cs/passed"; : > "$K/cs/done"; : > "$K/cr/passed"; : > "$K/rh/passed"; printf 'issue\t90\ncommit\t%s\nasked\t2026-11-09T12:00:00Z\n' "$X" > "$K/rh/ask"
  tw_hand "stage-closed $1 | stand-in: RM at $(printf %.12s "$X") candidate ${K##*/}"; yes_ "$1" "${K##*/}" 90 2026-11-09T13:00:00Z; echo yes > .vid/decide/queue/offer
  cs okay --production "$1"; P=$(sed -n "s/^asked \\([0-9]*\\) okay production-$1\$/\\1/p" "$T/out"); [ -n "$P" ] || fail 'no production okay'; D2=$K/d2; }
dp2() { Q=deploy-$P-$1; rm -rf "$T/r/$Q"; rr_put "$Q" report.txt "$(printf 'by: DP\ncommit: %s\ndecisions: none\n%s' "$X" "$2")"; rr_put "$Q" deploy.xml "$(rr_cases backup=pass deploy=pass)"
  rr_put "$Q" duties.txt "$(for d in service-switch-on backups point-in-time-recovery storage-versioning dns https monitoring; do printf '%s: done — on the host\n' "$d"; done)"; send "$Q"; }
reh() { mkdir -p "$K/rh" "$K/cr"; printf 'issue\t91\ncommit\t%s\nasked\t%s\n' "$X" "$(ago 0)" > "$K/rh/ask"; : > "$K/rh/passed"; : > "$K/cr/passed"; yes_ "$1" "${K##*/}" 91 "$(ago 0)"; }
st2() { nt step S05 ROW-017; mg 40 "$TN"; tw_hand 'row ROW-017 accepted'; fet; K2=.vid/decide/stage/2/1; mkdir -p "$K2"; printf 'issue\t900\ncommit\t%s\nasked\t2026-11-09T13:00:00Z\n' "$MC" > "$K2/ask"; echo "$MC" > "$K2/commit"; : > "$K2/named"; : > "$K2/passed"; : > "$K2/done"
  tw_hand "candidate 2 | stand-in: RM at $(printf %.12s "$MC") candidate 1"; }
mtu() { ( cd "$T/dev" && git checkout -q -B "fix-$1" main && echo "$1" > "fix-$1.txt" && git add -A && git -c user.name=a -c user.email=a@b commit -q -m "fix $1" && git push -q -f origin "fix-$1" && git checkout -q main )
  FP=$(gh pr create -R owner/code --head "fix-$1" --base main --title "fix $1" --body "$(printf 'ticket: #%s\n\nDecisions: none' "$1")" | sed 's#.*/##'); gh pr merge "$FP" -R owner/code --merge > /dev/null; ( cd "$T/dev" && git pull -q origin main ); }
keep() { rm -rf "$T.k"; cp -pR "$T" "$T.k"; }; back_() { _pw=$PWD; cd /; rm -rf "$T"; cp -pR "$T.k" "$T"; cd "$_pw"; }
