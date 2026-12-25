#!/bin/sh
# Purpose: selftest case — what the skills and RECORDS.md say of the spec's home and of who is in charge (SPEC-ON-GITHUB part 1, 1e). Each line of
# a script that a text quotes stands in both: word for word in the text, and, its <placeholders> left out, its words in their order on one line of the
# script that prints it, so neither moves without the other. vid-plan asks where the spec lives before ViD's own records, with no "not yet", and opens a spec
# someone else wrote; the hand-over is run without words first; the switch's take-over is the connect's; each skill that commits what a person approved
# asks who is in charge and sends the early copy, and the words for it stand in one text; Said-by: is written by hand only until the hooks are on;
# every setup key, file and log line of the home is in RECORDS.md. Skipped outside the plugin. Env: CHECKS.
# selftest-reads: the whole tree — the skills, the guides, RECORDS.md and the scripts whose lines they quote
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -f "$R/.claude-plugin/plugin.json" ] && [ -d "$R/skills" ] || { echo 'needs the plugin'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "spec-home-text: $*" >&2; exit 1; }
one() { tr '\n' ' ' < "$R/$1" 2>/dev/null | tr -s ' '; }
has() { case "$(one "$1")" in *"$2"*) ;; *) fail "$1 does not say: $2" ;; esac; }
no() { case "$(one "$1")" in *"$2"*) fail "$1 says: $2" ;; esac; }
# prints <script> <line>: one line of the script, no comment, holds the words between the line's <…>, in their order
prints() { L=$2 awk 'BEGIN { n = split(ENVIRON["L"], p, /<[^>]*>/) } /^[ \t]*#/ { next }
    { s = $0; for (i = 1; i <= n; i++) { if (p[i] == "") continue; k = index(s, p[i]); if (!k) next; s = substr(s, k + length(p[i])) } f = 1; exit } END { exit !f }' "$R/checks/$1"; }
# p <script> <line>: it prints it; q <text> <script> <line>: it does, and the text quotes it
p() { prints "$1" "$2" || fail "$1 does not print: $2"; }
q() { has "$1" "$3"; prints "$2" "$3" || fail "$1 quotes a line $2 does not print: $3"; }
# the scan sees a line that moved
printf 'x\n  echo "it is $A since $B; done"\n# it was <x> once\n' > "$T/s.sh"; R0=$R; R=$T; mkdir "$T/checks"; mv "$T/s.sh" "$T/checks/"; prints s.sh 'it is <who> since <when>; done' && ! prints s.sh 'it is <who> until <when>; done' && ! prints s.sh 'it was <x> once' && ! prints s.sh 'done <x> it is' || fail 'the scan does not tell a line that moved'; R=$R0
C=skills/vid-connect/SKILL.md; M=skills/vid-mode/SKILL.md; P=skills/vid-plan/SKILL.md; Y=skills/vid-connect/COPY.md; G='"${CLAUDE_PLUGIN_ROOT}/checks/github.sh"'
# vid-connect
q "$C" connect.sh '<login> is in charge since <date>; no lock is held'
q "$C" connect.sh '<login> runs the delivery since <date>: ask them for your change, or go on with it by /vid:vid-run <state repo>; no lock is held'
q "$C" connect.sh 'who is signed in to GitHub could not be read, or not recorded; no lock is held'
for l in 'connect in-charge: ' 'connect spec-home: not ready' 'say home-place' 'say spec-home'; do prints connect.sh "$l" || fail "connect.sh prints no $l"; done
has "$C" 'Never left out: the version when it was updated (`refresh: refreshed <version> …`), and `connect home-place:`.'; prints refresh.sh 'refresh: refreshed <version> <sha>'
for l in 'connect spec-home:' 'connect in-charge:' 'connect home-place:'; do has "$C" "\`$l\`"; done
has "$C" 'Do you take it over? They can no longer approve changes from their folder then.'; has "$C" '`--take-over "<their words>"`'
has "$C" 'sh checks/planner.sh setup spec-home <owner/name> --words "<their words>"'; p planner.sh 'spec-home:*'
q "$C" github.sh "ViD github: commits not made by this delivery were on the home's main: kept on vid-kept/<time>"
has "$C" 'commits the saved records do not name are kept here on the branch vid-kept/<time>'; p github.sh 'commits the saved records do not name are kept here on the branch '
q "$C" github.sh 'is not as this folder left it: <why> Nothing is saved; the next start goes on from there'
q "$C" github.sh "you can open the records in <state repo> but not the spec's home <home>: its owner lets you in on GitHub"
# vid-mode: the hand-over, told first; a switch that stops at the in-charge line
has "$M" '/vid:vid-mode in-charge <login> "<words>"'; has "$M" "sh $G hand-over <login>\`, without words"; has "$M" "sh $G hand-over <login> --words \"<their words>\""
q "$M" github.sh 'only they hand it over'; q "$M" github.sh 'the spec has no home of its own on GitHub yet'; q "$M" github.sh '/vid:vid-run <state repo>'; q "$M" mode.sh 'the connection is not ready'
q "$M" connect.sh 'connect in-charge: <login> is in charge since <date>'; has "$M" 'checks/connect.sh" start --take-over "<their words>"'
# vid-plan: the question, before ViD's own records; the spec someone else wrote
has "$P" 'Where should the spec itself live? In a private repository that everyone who writes the spec can open.'; has "$P" "setup spec-home <owner/name>"; has "$P" "sh $G home-open <owner/name> --words"
one "$P" | awk '{ a = index($0, "**Where the spec lives**"); b = index($0, "**Where ViD'"'"'s own records go**"); exit !(a && b && a < b) }' || fail "vid-plan does not ask where the spec lives before ViD's own records"
for f in "$P" skills/vid-init/SKILL.md; do one "$f" | grep -qF -- '-vid-home' || fail "$f offers no name for the spec's home"; done; no skills/vid-init/SKILL.md 'for example <owner>/<project>-vid-state'
p github.sh '-vid-home'; p github.sh 'home-open takes an empty folder'
# whoever approves: each skill that commits it, and one text for what to say
for s in vid-add vid-create-prd vid-design vid-fix vid-incorporate vid-init vid-plan vid-stage vid-tech-design vid-test-inventory; do f=skills/$s/SKILL.md
  has "$f" "$G copy held"; has "$f" 'copy push'; has "$f" '`${CLAUDE_PLUGIN_ROOT}/skills/vid-connect/COPY.md`'; no "$f" 'Nothing is approved here any more'; done
q "$Y" github.sh 'spec is planned from another folder since <date>, <login> in charge. Nothing is approved here any more: make this change in an empty folder, with /vid:vid-fix <the copy>, and <login> is asked for the yes'; q "$Y" github.sh 'ViD: approved here and not sent, so not in the spec: <commits>. <login> can make them a change'; q "$Y" github.sh 'held <login>'; has "$Y" 'commit nothing, and stop there'; has "$Y" 'I could not check whether someone else is in charge now.'
# Said-by:, by hand only until the hooks are on
has skills/vid-create-prd/SKILL.md '`Said-by: <that login>`'; has skills/vid-create-prd/SKILL.md "once they are on, ViD's hook writes it"; has skills/vid-init/SKILL.md 'the `Said-by:` line'; p hooks/commit-msg 'Said-by: '
# a save refused, and the folder's edited files, in the run and the re-plan
for s in vid-connect vid-run vid-replan vid-accept-step; do q "skills/$s/SKILL.md" github.sh 'the spec is not saved on GitHub yet: <why>'; done
for s in vid-run vid-replan vid-spec-publish; do q "skills/$s/SKILL.md" github.sh 'ViD github: replaces files edited in <folder>: <paths>'; done
has skills/vid-run/SKILL.md '`error spec-export (<n> running): '; p round.sh 'error <step> (<n> running): '; for s in vid-run vid-fix; do has "skills/$s/SKILL.md" '`ask-open <step> <i>`, `ask-open stage-<N> <i>`'; done; p land.sh 'ask-open $s $i'; p land.sh 'ask-open stage-$N $i'
q skills/vid-accept-step/SKILL.md decisions.sh 'fact unsaid #<n> <D-id>'; q skills/vid-accept-step/SKILL.md decisions.sh 'decisions export failed: <why>'
# help, the guides and the records
has skills/vid-help/SKILL.md '/vid:vid-mode in-charge <login>'; has skills/vid-help/SKILL.md "/vid:vid-plan <the spec's repository>"
TU=docs; TU=$TU/tutorials; for f in TUTORIAL-GITHUB-AUTO TUTORIAL-GITHUB-MANUAL OVERVIEW-GITHUB-AUTO OVERVIEW-GITHUB-MANUAL; do has "$TU/$f.md" "spec's"; no "$TU/$f.md" 'three private repositories'; done
for f in .vid/tw/in-charge .vid/tw/home-first .vid/home-at .vid/home-claim; do has RECORDS.md "| \`$f\`"; prints github.sh "$f" || prints lib.sh "$f" || fail "RECORDS.md lists $f, which no script writes"; done
for w in '`spec-home:`' '`spec-home <name> made\|exists at=`' '| `vid.login`' '`Said-by: <login>`' 'vid/in-charge' 'vid-kept/<UTC time>' 'saved in its home'; do has RECORDS.md "$w"; done
echo 'spec-home-text: ok'
