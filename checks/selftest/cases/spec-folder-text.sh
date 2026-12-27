#!/bin/sh
# Purpose: selftest case — the words for a change to the spec made in a folder of one's own (SPEC-ON-GITHUB part 2, R19, R20). Each of the five verbs sends a spec
# folder to one text, in one same line, before its own first rule (the line for a Codex conversation apart), and says no more of it. That text opens, starts and ends the folder, hands the draft in where the verb
# asks, gives the yes to the login in charge alone, has a row for each answer of the delivery's, and names no landing, no ask, no lock and no
# ticket but to forbid them; each command it gives is one its script takes, each line it quotes one a script prints. vid-connect sends every other verb away.
# RECORDS.md has each file and line of part 2; help and both GitHub guides point to one page, which alone names both contracts. Skipped outside the plugin. Env: CHECKS.
# selftest-reads: the whole tree — the skills, the guides, RECORDS.md and the scripts whose lines they quote
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -f "$R/.claude-plugin/plugin.json" ] && [ -d "$R/skills" ] || { echo 'needs the plugin'; exit 77; }
fail() { echo "spec-folder-text: $*" >&2; exit 1; }
one() { tr '\n' ' ' < "$R/$1" 2>/dev/null | tr -s ' '; }
has() { case "$(one "$1")" in *"$2"*) ;; *) fail "$1 does not say: $2" ;; esac; }
says() { grep -v '^[[:space:]]*#' "$R/checks/$1" | grep -qF -- "$2" || fail "$1 does not hold: $2"; }
F=skills/vid-connect/SPEC-FOLDER.md; [ -f "$R/$F" ] || fail "no $F"
L='With `.vid/spec-folder` here, or typed with the spec'"'"'s repository `<owner/name>` in an empty folder: `${CLAUDE_PLUGIN_ROOT}/skills/vid-connect/SPEC-FOLDER.md` first; it says what differs there.'
for v in add fix stage incorporate design; do f=$R/skills/vid-$v/SKILL.md; [ "$(grep -cF "$L" "$f")" = 1 ] && [ "$(grep -ciE 'spec-folder|hand-in' "$f")" = 1 ] || fail "vid-$v does not have the one line, or says more"
  [ "$(awk '/^# / { h = 1; next } h && NF && !/^[*][*]In a Codex conversation,[*][*]/ { print; exit }' "$f" | grep -cF "$L")" = 1 ] || fail "vid-$v's line does not stand first"; has "$F" "/vid:vid-$v"; done
for f in "$R"/skills/*/SKILL.md; do ! grep -qF 'SPEC-FOLDER.md' "$f" || case $f in */vid-add/*|*/vid-fix/*|*/vid-stage/*|*/vid-incorporate/*|*/vid-design/*|*/vid-connect/*) ;; *) fail "$f takes a spec folder" ;; esac; done
has skills/vid-connect/SKILL.md '`SPEC-FOLDER.md` beside this file is the whole of the start and the end'; has skills/vid-connect/SKILL.md 'called by any other, start nothing'
# what is never done there is in the one paragraph that forbids it, and nowhere else
N=$(awk '/^\*\*Never here:\*\*/ { o = 1 } o && !NF { exit } o' "$R/$F"); [ -n "$N" ] || fail 'nothing is forbidden'; for w in 'the records, the lock, a ticket' 'a commit by you' 'land.sh <n> --words' 'queue.sh ask draft' 'ask decision'; do printf '%s' "$N" | tr '\n' ' ' | grep -qF -- "$w" || fail "it does not forbid: $w"; done
awk '/^\*\*Never here:\*\*/ { o = 1 } !o { print } o && !NF { o = 0 }' "$R/$F" > "${TMPDIR:-/tmp}/sft.$$"; trap 'rm -f "${TMPDIR:-/tmp}/sft.$$"' EXIT; ! grep -nE 'land\.sh|queue\.sh|lock-take|state-save|tw-|/vid:vid-(run|next|tickets)' "${TMPDIR:-/tmp}/sft.$$" || fail 'it asks for a landing, the queue, the records or a ticket'
# its commands and the lines it quotes
for w in 'checks/github.sh" change-open <owner/name>' 'checks/connect.sh" start' 'checks/connect.sh" end' 'sh checks/change.sh hand-in <d>' 'sh checks/change.sh yes <n> "<their words>"' 'sh checks/github.sh change-list <n>' '--replaces <d>' 'hand-in <the new draft> --again <n>' 'the login in charge is the `login:` of `.vid/spec-folder`' 'Never ask anybody else for that yes.'; do has "$F" "$w"; done
for w in '  hand-in) ' '  yes) ' '3:--again)' 'not handed in, nothing is lost: run it again'; do says change.sh "$w"; done; for w in '  change-open)' '  change-list)'; do says github.sh "$w"; done; says land.sh '--replaces) '
for w in 'connect spec-folder: $_sh at ' '; in charge: ' 'so the folder stays at ' "echo 'connect: ready'"; do says connect.sh "$w"; done
for w in 'vid: in at' 'vid: back' 'vid: no' 'renumbered: <old> -> <new>'; do has "$F" "$w"; done; if [ -d "$R/contract/spec" ]; then for w in 'vid: in at ' 'vid: back ' 'vid: no '; do grep -qF "	$w	" "$R/contract/spec/CONTRACT.md" || fail "the contract has no $w"; done; fi
# an answer counts for the version it was given to; a design round's draft names what it replaces by itself, and its work copy is put aside
for w in 'only for the version handed in last' 'takes no `--replaces`' 'mv .vid/design/work .vid/design/work-<d>'; do has "$F" "$w"; done; says design-work.sh 'WK=.vid/design/work'; says design-work.sh '${RP:+--replaces "$RP"}'; ! grep -v '^#' "$R/checks/design-work.sh" | grep -qF -- '--replaces)' || fail 'design-work.sh takes --replaces now'
# the rows the plan's analysis adds in GitHub manual come with the change
for w in '`| origin: plan pin <package>`' '`| origin: plan provides <id> v<n>`' 'a row paid at deploy gate 1' 'its hostility row' 'PLAN.md is the delivery'; do has "$F" "$w"; done; has skills/vid-answer/SKILL.md 'sh checks/change.sh land <n> [--plan <file>] [--plan-md <file>]'; has skills/vid-answer/SKILL.md 'skills/vid-plan/PLACING.md`'; has "$F" '`${CLAUDE_PLUGIN_ROOT}/skills/vid-plan/SKILL.md`'; for w in '- **Pin rows**' '- **Provider rows**' '- **The standing rows.**'; do has skills/vid-plan/SKILL.md "$w"; done; says change.sh '--plan-md) '
# the review of a change names the version it is of
has skills/vid-answer/SKILL.md 'sh checks/change.sh reviewed <n> <folder>/answer <folder>'
# the planner's requests (THREE-LAYERS-3, R5, R9): shown where a verb is typed with no words, each call one its script takes, what may never be answered, and the page for people
has "$F" '**A verb typed with no words:** after the start (section 2), `sh checks/change.sh requests`'; for w in 'checks/change.sh request <n>' 'checks/change.sh hand-in <d> --answers <n>' 'checks/change.sh answer <n> question "' 'checks/change.sh answer <n> nothing "' 'checks/change.sh requests --wait' 'Never `nothing` for a disputed criterion' 'What the request does not ask for stays as it is' 'it is begun on their word'; do has "$F" "$w"; done
for w in '  requests) ' '  request) ' '  answer) ' '--answers)' '"answered #$c' 'request #'; do says change.sh "$w"; done
for w in '## 3. The spec, the planner and DevAgent on three computers' 'gh auth setup-git' '`spec-writer: home`' '/vid:vid-plan <owner>/<the spec'"'"'s repository>' '/vid:vid-devagent <owner/repo> <name>' 'Who can read a request' 'Not seen in a recorded run'; do has docs/tutorials/YOUR-SPEC-AND-OTHER-PEOPLE.md "$w"; done
has skills/vid-init/SKILL.md 'it cannot be planned from another computer'; has skills/vid-init/SKILL.md '`/vid:vid-plan <the copy>` there, in an empty folder'; has skills/vid-connect/COPY.md 'in an empty folder, with /vid:vid-fix <the copy>'
# the records
for w in '| `.vid/tw/changes/log`' '| `.vid/tw/changes/others`' '| `.vid/tw/changes/<n>/`' '| `.vid/tw/changes/<n>/<head>/`' '| `.vid/change-<n>.lock`, `.vid/change-<n>.new.lock`' '| `.vid/spec-folder`' '| `.vid/tw/reviews/<k>/`' '`vid-change/<UTC time>-<login>`' '`Change: #<n> <head>`' '`Proposed-by: <login>`' '`Renumbered: <old> -> <new>, …`' '`stages-closed: <' '`handed`, in a spec folder' '`holder`' '`shown` ('; do has RECORDS.md "$w"; done
for s in $(grep -oE '(^|[^a-z_])lg [a-z]+ ' "$R/checks/change.sh" | awk '{ print $NF }' | sort -u); do grep '^| `.vid/tw/changes/log`' "$R/RECORDS.md" | grep -qE "\`$s[ \`[]" || fail "RECORDS.md does not list the state $s of a change"; done
# one page for people
PG=YOUR-SPEC-AND-OTHER-PEOPLE.md; TU=docs; TU=$TU/tutorials; [ -f "$R/$TU/$PG" ] || fail "no $PG"; for w in contract/CONTRACT.md contract/spec/CONTRACT.md /vid:vid-spec-review 'answer change:<n> yes' 'Do not press Merge'; do has "$TU/$PG" "$w"; done
for v in add fix stage incorporate design; do has "$TU/$PG" "/vid:vid-$v <owner>/<the spec's repository>"; has skills/vid-help/SKILL.md "/vid:vid-$v"; done; has skills/vid-help/SKILL.md "$TU/$PG"; has skills/vid-help/SKILL.md 'with its name, `<owner/name>`, in an empty folder'
for f in START-HERE OVERVIEW-GITHUB-AUTO OVERVIEW-GITHUB-MANUAL TUTORIAL-GITHUB-AUTO TUTORIAL-GITHUB-MANUAL; do has "$TU/$f.md" "]($PG)"; done
! grep -lF 'contract/spec/CONTRACT.md' "$R"/skills/*/*.md "$R"/skills/*/*/*.md 2>/dev/null | grep . || fail 'a skill explains the contract beside the one page'
echo 'spec-folder-text: ok'
