#!/bin/sh
# Purpose: selftest case — /vid fix in a project whose init stopped before its end, and init's continuation. A text check of
# ViD's own skills. Convicts unless: vid-fix, before its version-skew paragraph, holds one paragraph that reads
# `.vid/metrics-events` for `stage name=init state=start` with no `stage name=init state=end` after it, says init has not
# finished (PRD.md ratified or not, INVENTORY.md written or not, checks/ not installed), hands the correction to /vid init and
# stops, refreshing nothing and editing no file; vid-init's guard against a second init names the end event, so a project
# whose init has not ended is not refused; and vid-init holds a paragraph for an init that stopped that names the start with
# no end, the adoption, the typed append, asks only what the written files leave open and goes on from the first step whose
# output is missing. Reads skills/: exits 77 where checks/ stands alone. Env: CHECKS.
# selftest-reads: the files skills/vid-fix/SKILL.md, skills/vid-init/SKILL.md — the skill texts it reads by name
set -eu
F="$CHECKS/../skills/vid-fix/SKILL.md"; I="$CHECKS/../skills/vid-init/SKILL.md"
[ -f "$F" ] && [ -f "$I" ] || exit 77
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "fix-init-unfinished-text: $*" >&2; exit 1; }
# para <file> <words>: the first paragraph (lines between blank lines) of <file> holding <words>, joined on one line
para() { awk -v w="$2" 'NF { p = p (p == "" ? "" : " ") $0; next } { if (index(p, w)) { print p; exit } p = "" } END { if (index(p, w)) print p }' "$1" | head -n 1; }
# 1. vid-fix: the check, before the version skew
awk '/^\*\*Version skew/ { exit } { print }' "$F" > "$T/fix-before"
P=$(para "$T/fix-before" 'stage name=init state=start')
[ -n "$P" ] || fail 'vid-fix has no paragraph before its version skew that reads stage name=init state=start'
for w in '.vid/metrics-events' 'stage name=init state=end' '/vid init' 'PRD.md' 'INVENTORY.md' 'checks/'; do
  printf '%s\n' "$P" | grep -qF -- "$w" || fail "vid-fix's paragraph for an unfinished init does not name $w"; done
printf '%s\n' "$P" | grep -qiE 'not (yet )?finished' || fail "vid-fix's paragraph does not say init has not finished"
printf '%s\n' "$P" | grep -qiE 'and stop' || fail "vid-fix's paragraph does not stop"
printf '%s\n' "$P" | grep -qiE 'refreshes nothing' && printf '%s\n' "$P" | grep -qiE 'edits no file' || fail "vid-fix's paragraph does not say it refreshes nothing and edits no file"
printf '%s\n' "$P" | grep -qF 'refresh.sh' && fail "vid-fix's paragraph for an unfinished init runs the refresh"
# 2. vid-init: the guard names the end event
G=$(para "$I" 'vid-placement')
[ -n "$G" ] || fail "vid-init has no guard naming the vid-placement block"
printf '%s\n' "$G" | grep -qF 'stage name=init state=end' || fail "vid-init's guard does not name the end event, so it refuses an init that stopped"
# 3. vid-init: the continuation
C=$(para "$I" '**An init that stopped')
[ -n "$C" ] || fail 'vid-init has no paragraph that continues an init that stopped'
for w in 'stage name=init state=start' 'stage name=init state=end' 'adoption' 'typed append' 'first step whose output is missing'; do
  printf '%s\n' "$C" | grep -qF -- "$w" || fail "vid-init's continuation does not name: $w"; done
printf '%s\n' "$C" | grep -qiE 'asks only what' || fail "vid-init's continuation does not ask only what the written files leave open"
exit 0
