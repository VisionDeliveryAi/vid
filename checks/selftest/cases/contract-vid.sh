#!/bin/sh
# Purpose: selftest case — the contract's number on ViD's side (contract/CONTRACT.md; docs/specs/CONTRACT-DOC-SPEC.md section 8, F1, F5, F6, F9, F10).
# The number is one in checks/lib.sh, the contract's first line and dm.sh. On GitHub manual's toy in GitHub auto, connect.sh start puts it on
# the five labels of ViD's work, once: a call after that writes none and starts nothing for it, with an older number on record they are written
# again, and after a time in GitHub manual too; one label that fails ends the call, the lock freed and nothing logged, and the next call writes all
# five. A project with nothing posted gets no label. In GitHub manual no label is written, though ViD may not and the log holds a ticket; after an older number the
# page for the team is named once, never with the team's own rules on record. A ticket posted in the words of the release before is not
# amended or commented for them. Each kind of report results.sh reads, taken from the contract's samples, is read as it was
# before the contract, in both GitHub modes. Skips where contract/ and devagent/ are both absent (a project's layout). Env: CHECKS.
# selftest-reads: the whole tree — contract/ and its samples, every script of checks/ and dm.sh
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
O=$T/out; fail() { echo "contract-vid: $*" >&2; cat "$O" >&2 2>/dev/null; exit 1; }
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/contract" ] || [ -d "$R/devagent" ] || { echo 'needs contract/'; exit 77; }
K=$R/contract; [ -f "$K/CONTRACT.md" ] || fail 'no contract/CONTRACT.md'

# F1: one number
N=$(sed -n '1s/^# ViD contract \([0-9][0-9]*\)$/\1/p' "$K/CONTRACT.md"); [ -n "$N" ] || fail "the contract's first line names no number"
[ "$(grep -c "^CONTRACT=$N\$" "$CHECKS/lib.sh" || true)" = 1 ] || fail "checks/lib.sh has no line CONTRACT=$N"
grep -q "DMFORM=$N;" "$R/devagent/dev-manager/dm.sh" || fail "dm.sh's DMFORM is not $N"

# F5, F6: the labels
if ! (
  . "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
  mn_project "$T/p"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md; gh repo create owner/vid-state --private > /dev/null
  # a label named in $T/no cannot be written
  mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\nif [ "$1 $2" = "label create" ] && grep -qxF -e "$3" -e all "%s" 2>/dev/null; then echo "HTTP 403: Resource not accessible" >&2; exit 1; fi\nexec "%s" "$@"\n' "$T/no" "$T/bin/gh-fake" > "$T/bin/gh"; chmod +x "$T/bin/gh"
  mode() { printf 'setup-answered key=github-mode value="%s" words="the toy" at=2026-11-03T09:00:00Z\n' "$1" >> .vid/plan/setup; }
  C() { RC=0; : > "$FAKEGH/log"; sh "$CHECKS/connect.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
  go() { C start; [ "$RC" = 0 ] && grep -qx 'connect: ready' "$T/out" || fail "$1: the start exited $RC"; made=$(sed -n 's/^gh label create \([^ ]*\) .*/\1/p' "$FAKEGH/log" | paste -sd ' ' -); said=$(sed -n 's/^connect contract: //p' "$T/out"); cp "$T/out" "$T/go"; sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail "$1: the end failed"; }
  none() { [ -z "$made" ] || fail "$1: labels written: $made"; [ "$said" = "${2:-}" ] || fail "$1: said '$said'"; }
  five() { [ "$made" = 'vid:ticket vid:run vid:grade vid:deploy vid:board' ] && [ "$said" = "contract $N on the work labels" ] || fail "$1: the labels written are '$made', said '$said'"; }
  last() { grep '^contract ' .vid/tw/log | tail -n 1; }; old() { sed "s/^contract $N $1 /contract 1 $1 /" .vid/tw/log > "$T/lg"; cat "$T/lg" > .vid/tw/log; }
  mode auto; go 'a new project'; none 'a new project'; last | grep -qE "^contract $N auto at=[0-9TZ:-]+\$" || fail "a new project logged '$(last)'"
  # an update: ViD's work posted before it, nothing to post now
  echo 'published 7 kind=step step=S01 rows=ROW-003 at=2026-11-03T09:00:00Z' >> .vid/tw/log; grep -v '^contract ' .vid/tw/log > "$T/lg"; cat "$T/lg" > .vid/tw/log
  go 'the first call after the update'; five 'the first call after the update'
  for x in "ticket=a ticket" "run=a close run" "grade=a stage grade" "deploy=a deploy okay" "board=its messages to a DevAgent"; do [ "$(cat "$FAKEGH/labels/vid:${x%%=*}")" = "ViD: ${x#*=} (contract $N)" ] || fail "the label ${x%%=*} says '$(cat "$FAKEGH/labels/vid:${x%%=*}")'"; done
  [ "$(grep -n '^connect contract' "$T/go" | cut -d: -f1)" -gt "$(grep -n '^connect access: ok' "$T/go" | cut -d: -f1)" ] || fail 'the labels are written before the access check'
  go 'the call after it'; none 'the call after it'; [ "$(grep -c '^contract ' .vid/tw/log)" = 1 ] || fail 'a call with nothing new logged the number again'
  # a call with nothing new starts no program for it: contract-sync itself is not run
  mkdir "$T/shim"; printf '#!/bin/sh\nfor a do [ "$a" != contract-sync ] || echo ran >> "%s"; done\nexec /bin/sh "$@"\n' "$T/ran" > "$T/shim/sh"; chmod +x "$T/shim/sh"
  P0=$PATH; PATH=$T/shim:$PATH; go 'the call with nothing new'; [ ! -f "$T/ran" ] || fail 'a call with nothing new runs contract-sync'; old auto; echo vid:grade > "$T/no"; C start; PATH=$P0; [ -s "$T/ran" ] || fail 'the count of contract-sync counts nothing'
  # a label that fails
  [ "$RC" = 1 ] && grep -q '^connect contract: .*vid:grade' "$T/out" && ! grep -q '^connect: ready' "$T/out" || fail "a label that fails did not end the call by its name (exit $RC)"
  [ -z "$(mn_lock)" ] || fail 'a label that fails left the lock held'; last | grep -q '^contract 1 auto ' || fail "a label that fails is logged as done: $(last)"
  rm "$T/no"; go 'the call after a label failed'; five 'the call after a label failed'
  # GitHub manual: no label, though ViD may write none and a ticket is on record; the page only after an older number
  echo all > "$T/no"; mode manual; go 'the first call in GitHub manual'; none 'the first call in GitHub manual'; last | grep -q "^contract $N manual " || fail 'GitHub manual is not logged'
  old manual; go 'GitHub manual after an older number'; none 'GitHub manual after an older number' 'the page for the team changed: hand it over again (sh checks/results.sh team --hand)'; go 'and the next'; none 'and the next'
  old manual; cp .vid/tw/settings "$T/s0"; echo 'team-rules: .github/CONTRIBUTING.md' >> .vid/tw/settings; go "the team's own rules"; none "the team's own rules"; cat "$T/s0" > .vid/tw/settings
  # and back: GitHub auto's own newest line rules
  rm "$T/no"; old auto; mode auto; go 'back in GitHub auto'; five 'back in GitHub auto'; mode manual; go 'manual again'; mode auto; go 'auto again'; none 'auto again'
); then exit 1; fi

# F9: a ticket posted in the words of before
if ! (
  mkdir "$T/f9" "$T/oldc"; for x in "$CHECKS"/*; do [ "${x##*/}" = selftest ] || cp -R "$x" "$T/oldc/"; done; NEW=$CHECKS; T0=$T; T=$T/f9
  sed "s/ViD contract '\"\$CONTRACT\"'[.]/ViD results format 1./g" "$NEW/writer.sh" > "$T0/oldc/writer.sh"; ln -s "$NEW/selftest" "$T0/oldc/selftest"
  . "$CHECKS/selftest/fixtures/tw-toy.sh"; tw_toy "$T/toy"; CHECKS=$T0/oldc; tw_skel && tw_start S02 && tw_post step S02 || { cat "$T"/sk "$T"/werr "$T"/post > "$T0/out" 2>/dev/null; fail 'the ticket of before was not posted'; }
  CHECKS=$NEW; I=$FAKEGH/issues/$TW_N; cat "$I/body" "$I"/comments/* 2>/dev/null | grep -q 'ViD results format 1[.]' || fail 'the ticket of before does not hold the old words'
  sum() { cat "$I/body" "$I"/comments/* 2>/dev/null | cksum; }; S0=$(sum); C0=$(ls "$I/comments" 2>/dev/null | grep -c . || true)
  sh "$CHECKS/writer.sh" due > "$T0/out" 2>&1 || :; ! grep -q "$TW_N" "$T0/out" || fail 'an amendment or a note is due for the new words'
  sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$CHECKS/github.sh" lock-take t > "$T0/out" 2>&1 || fail 'no lock'
  for k in 1 2; do sh "$CHECKS/round.sh" step > "$T0/out" 2>&1 || fail "the round's step failed"; done
  [ "$(sum)" = "$S0" ] && [ "$(ls "$I/comments" 2>/dev/null | grep -c . || true)" = "$C0" ] || fail 'the ticket of before was changed or commented'
); then exit 1; fi

# F10: each kind of report, by the contract's own samples
T0=$T; T=$T/f10; mkdir "$T"; . "$CHECKS/selftest/fixtures/results-reports.sh"; rr_project; RS=$CHECKS/results.sh
rr_ticket 12 step '> ROW-12 | behavior | a | b | n/a | Each name is searched. | REQ-1 | origin: REQ-1
- ROW-12 marks: none
> ROW-14 | behavior | a | b | n/a | Any word is found. | REQ-1 | origin: REQ-1
- ROW-14 marks: none
> ROW-15 | behavior | a | b | n/a | The list shows. | REQ-1 | origin: REQ-1
- ROW-15 marks: none
> rule | RULE-3 | Every save is logged | sites: every save | 1 | origin: plan REQ-1
- RULE-3 marks: rule' '- ROW-1' "- ROW-12: make this row's fail-if true, and nothing else"
sed 's/^- primary: alpha$/- primary: chromium/' .vid/tw/out/issue-12.md > "$T/t12"; cat "$T/t12" > .vid/tw/out/issue-12.md
# smp <sample> [<id>]: a sample's report sent, its commit and its head's twelve characters the toy's own
smp() { i=$(ls "$K/examples/$1" | grep -vx expect); j=$(printf %s "${2:-$i}" | sed "s/4f1c0b7d2a9e/$RR_H12/"); rm -rf "$T/r/$j"; cp -R "$K/examples/$1/$i" "$T/r/$j"
  find "$T/r/$j" -type f | while read -r f; do sed "s/4f1c0b7d2a9e6835c1d07be4f2a86939d5e01c7b/$RR_H/" "$f" > "$T/f"; cat "$T/f" > "$f"; done; rr_send "$j"; }
rd() { echo "== $1"; shift; sh "$RS" "$@" 2>&1 | sed "s/$RR_H/<c>/g; s/$RR_H12/<h>/g"; }
ask() { mkdir -p "$1"; printf 'issue\t%s\ncommit\t%s\nasked\t2026-11-19T09:00:00Z\n' "$2" "$RR_H" > "$1/ask"; [ -z "${3:-}" ] || printf '%b\n' "$3" >> "$1/ask"; }
ask .vid/decide/close/S02/1 31 'chunk\tp1c1\tchromium\tROW-12 RULE-3'; ask .vid/decide/close/S03/1 32 'chunk\tp1cx\tchromium\trest'; ask .vid/decide/grade/33 33 'reqs\tREQ-1 REQ-3'; ask .vid/decide/stage/1/1 40; ask .vid/decide/stage/1/1/d1 40
kinds() { smp M-76-"$1"red; smp M-72-"$1"chunk; smp M-74-"$1"staging; rd close close --step S02; rd deploy deploy --stage 1; }
{ for s in M-77-head M-78-ticket-grade M-79-sort M-72-none-left M-73-stage-grade; do smp $s; done; kinds ''
  rd head read --ticket 12 --pr 21 --head "$RR_H"; rd rest close --step S03; rd grade grade --ask 33; smp M-74-failed; rd deploy-failed deploy --stage 1
  for x in $(git --git-dir=.vid/code for-each-ref --format='%(refname:lstrip=3)' refs/heads/vid-results/); do git --git-dir=.vid/code update-ref -d "refs/heads/vid-results/$x"; done
  mkdir -p .vid/plan; printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T09:00:00Z\n' > .vid/plan/setup
  kinds manual-; smp M-80-results; rd at read --ticket 12 --at "$RR_H"; smp M-80-pull-request; rd at-two read --ticket 12 --at "$RR_H"; } > "$T/got" 2>&1
cat > "$T/want" <<'W'
== close
chunk	p1c1	incomplete	1
row	p1c1	chromium	ROW-12	passed
row	p1c1	chromium	RULE-3	not run	RULE-3 with no case
== deploy
d1	passed	1
staging	https://staging.shop.example
signin	buyer	https://staging.shop.example/in/buyer
seed	synthetic
stays	up
seam	SEAM-2	real	
duty	log-in	done	each role signs in
duty	environments	done	the settings are apart from the live ones
duty	outside-services	done	the test accounts are used
duty	sending-domain	not needed	no mail leaves staging
duty	deploy-notes	done	in the report
duty	captures	done	each page once
== head
ticket 12, pull request 21, head <c>
report T2 red-12-1 read: 0 passed, 1 failed, 0 errored, 0 skipped
report head pr-21-<h>-1 read: chromium 1 passed, 0 failed, 0 errored, 0 skipped;
report grade grade-pr-21-<h>-1 read
report sort sort-pr-21-<h>-1 read
ROW-12	behavior	red	passed	inconclusive	promised 3 items, saw 2; control ROW-1 did not pass at T3
ROW-14	behavior	no-red	missing	waits	no T2 lists it; no case
ROW-15	behavior	no-red	missing	waits	no T2 lists it; no case
RULE-3	rule	no-red	missing	waits	T2: no case; covers 7; no case
ROW-1	regression	n/a	missing	n/a	no case
finding: rule low — a button is named in two ways
list: ROW-14
list: RULE-3
request: RULE-3 — a customer meets it — breached test — a name with an accent is not among its cases
disputed: ROW-14 — REQ-3, "any word of its name"
open grade line: RULE-3
engines: chromium firefox
environments: 2
retested: ROW-12
retested-why: ROW-12 weak
== rest
chunk	p1cx	green	1
== grade
ask	read	1
grade	REQ-1	pass	every search of the list is found		
grade	REQ-3	facade	the page is there, nothing is saved		
finding	finding: bug high — a saved search is lost — on the list — save, sign out, sign in
== deploy-failed
d1	failed	2	migrate	no
== close
chunk	p1c1	incomplete	1
row	p1c1	chromium	ROW-12	passed
row	p1c1	chromium	RULE-3	not run	RULE-3 with no case
== deploy
d1	passed	1
staging	https://staging.shop.example
seed	synthetic
stays	up
duty	log-in	done	each role signs in
duty	environments	done	the settings are apart from the live ones
duty	outside-services	done	the test accounts are used
duty	sending-domain	not needed	no mail leaves staging
duty	deploy-notes	done	in the report
duty	captures	done	each page once
== at
ticket 12, at <c>
report T2 red-12-1 read: results.xml 1 passed, 0 failed, 0 errored, 0 skipped;
report head step-12-<h>-1 read: results.xml 1 passed, 0 failed, 0 errored, 0 skipped;
report grade none
report sort none
ROW-12	behavior	no-red	passed	n/a	T2: it passed
ROW-14	behavior	n/a	missing	n/a	no case
ROW-15	behavior	n/a	missing	n/a	no case
RULE-3	rule	n/a	missing	n/a	covers 7; no case
ROW-1	regression	n/a	missing	n/a	no case
case	ROW-12	test_ROW_12_finds_each_name
== at-two
ticket 12, at <c>
report T2 red-12-1 read: results.xml 1 passed, 0 failed, 0 errored, 0 skipped;
report head pr-21-<h>-1 read: results.xml 1 passed, 0 failed, 0 errored, 0 skipped;
report head step-12-<h>-1 read: results.xml 1 passed, 0 failed, 0 errored, 0 skipped;
report grade none
report sort none
ROW-12	behavior	no-red	passed	n/a	T2: it passed
ROW-14	behavior	n/a	missing	n/a	no case
ROW-15	behavior	n/a	missing	n/a	no case
RULE-3	rule	n/a	missing	n/a	covers 7; no case
ROW-1	regression	n/a	missing	n/a	no case
case	ROW-12	test_ROW_12_finds_each_name
W
[ -z "${CV_SHOW:-}" ] || cp "$T/got" "$CV_SHOW"
diff "$T/want" "$T/got" > "$T0/out" || fail 'a report is read otherwise than before (above, > now)'
exit 0
